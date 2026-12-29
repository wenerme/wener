// #region Target and status

export type AgentRemoteTarget = {
  /** 绑定一次运行实例，不是平台 Session ID。实例重启或被替换时必须换新值，旧值不得重新分配。 */
  instanceId: string;
  /** 预期的运行器会话。读取须核对响应身份；写入须由运行端在投递时核对，暂存后释放也须复核。 */
  runtimeSessionId?: string;
};

/** 取消本地等待，不撤销已派发的操作。 */
export type AgentRemoteRequestOptions = { signal?: AbortSignal };

export type AgentRemoteStatus = {
  target: AgentRemoteTarget;
  /** 运行器种类，例如 pi、codex 或 claude-code。 */
  agentType: string;
  title?: string;
  activity: 'Idle' | 'Busy' | 'Unknown';
};

// #endregion

// #region Delivery

export type SendAgentRemoteMessageRequest = {
  target: AgentRemoteTarget;
  /** 关联请求与回执，不提供幂等保证。 */
  requestId: string;
  /** 普通文本：空闲时可启动下一轮，忙碌时只续接下一轮。不展开运行器命令。 */
  text: string;
};

export type AgentRemoteSendReceipt = { requestId: string } & (
  | { outcome: 'Acknowledged' } // 确认桥已处理请求，不证明输入已入队或消费。
  | { outcome: 'Held' } // 桥报告暂存；不保证持久化或后续投递。
  | { outcome: 'NotSent'; reason?: string } // 能确认没有派发。
  | { outcome: 'Rejected'; reason?: string } // 远端明确确认请求未产生更改。
  | { outcome: 'DeliveryUnknown'; reason?: string } // 可能已派发，未获可信回执。
);

// #endregion

/** 直接控制已有的在线实例，不创建平台会话、Input 或 Run。 */
export interface IAgentRemoteControlService {
  /** 读取被授权实例的实时状态；须核对响应的 instanceId 和请求指定的 runtimeSessionId。失败不视为离线或空闲。 */
  getStatus(target: AgentRemoteTarget, options?: AgentRemoteRequestOptions): Promise<AgentRemoteStatus>;

  /**
   * 运行端在实际投递（含暂存后释放）前须基于可信的原调用方身份复检授权，
   * 核对自身 instanceId 及请求指定的 runtimeSessionId。无法核验或校验不通过时不投递。
   * 只有确认未派发才返回 NotSent；派发后无可信回执则返回 DeliveryUnknown，不自动重发。
   */
  send(input: SendAgentRemoteMessageRequest, options?: AgentRemoteRequestOptions): Promise<AgentRemoteSendReceipt>;
}
