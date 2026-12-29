export type WorkspaceRequestOptions = { signal?: AbortSignal };
export type WorkspacePageRequest = { cursor?: string; limit?: number };
export type WorkspacePage<T> = { items: readonly T[]; nextCursor?: string };

// #region Registry

export type WorkspaceBackend = { type: 'Virtual' | 'Cloud' } | { type: 'Remote'; hostId: string };
export type WorkspaceOwner = { type: 'User' | 'Team' | 'ServiceAccount'; id: string };

export type WorkspaceInfo = {
  id: string;
  key?: string;
  title: string;
  owner: WorkspaceOwner;
  parentId?: string;
  path?: string;
  type: WorkspaceBackend['type'];
  state: 'Unknown' | 'Ready' | 'Unavailable' | 'Error';
  revision: number;
  capabilities: readonly ('ReadFile' | 'WriteFile' | 'FileVersion' | 'Execute' | 'Terminal')[];
};

/** 根工作区默认归当前主体，后端默认 Virtual；子级绑定相对父工作区根。 */
export type CreateWorkspaceRequest = { key?: string; title: string; path?: string } & (
  | { parentId: string; backend?: never; owner?: never }
  | { parentId?: never; backend?: WorkspaceBackend; owner?: WorkspaceOwner }
);
export type GetWorkspaceRequest = { workspaceId: string };
export type ListWorkspaceRequest = WorkspacePageRequest & { parentId?: string | null };
export type MoveWorkspaceRequest = { workspaceId: string; revision: number; parentId: string | null; path: string | null };

export interface IWorkspaceService {
  createWorkspace(input: CreateWorkspaceRequest, options?: WorkspaceRequestOptions): Promise<WorkspaceInfo>;
  getWorkspace(input: GetWorkspaceRequest, options?: WorkspaceRequestOptions): Promise<WorkspaceInfo | undefined>;
  listWorkspace(input?: ListWorkspaceRequest, options?: WorkspaceRequestOptions): Promise<WorkspacePage<WorkspaceInfo>>;
  /** 按工作区版本调整目录绑定，不复制、删除或跨后端迁移文件。 */
  moveWorkspace(input: MoveWorkspaceRequest, options?: WorkspaceRequestOptions): Promise<WorkspaceInfo>;
}

// #endregion

// #region Files

/** 文件路径相对已解析的工作区根，不接收宿主物理路径。 */
export type WorkspaceFileRef = { workspaceId: string; path: string };
export type WorkspaceFile = { path: string; kind: 'File' | 'Directory'; size?: number; etag?: string };
export type ListWorkspaceFileRequest = WorkspacePageRequest & { workspaceId: string; directory?: string };
export type ReadWorkspaceFileRequest = WorkspaceFileRef & { versionId?: string };
export type WriteWorkspaceFileRequest = WorkspaceFileRef & { content: Uint8Array; ifMatch?: string };
export type ListWorkspaceFileVersionRequest = WorkspaceFileRef & WorkspacePageRequest;
export type RestoreWorkspaceFileVersionRequest = WorkspaceFileRef & { versionId: string; ifMatch?: string };
export type WorkspaceFileVersion = { id: string; createdAt: string; size?: number };

export interface IWorkspaceFileService {
  listFile(input: ListWorkspaceFileRequest, options?: WorkspaceRequestOptions): Promise<WorkspacePage<WorkspaceFile>>;
  readFile(
    input: ReadWorkspaceFileRequest,
    options?: WorkspaceRequestOptions,
  ): Promise<{ file: WorkspaceFile; content: Uint8Array }>;
  /** `ifMatch` 比较当前文件的 ETag；后端不支持原子条件写入时不回退到无条件写入。 */
  writeFile(input: WriteWorkspaceFileRequest, options?: WorkspaceRequestOptions): Promise<WorkspaceFile>;
  /** 后端不支持文件版本时明确拒绝，不返回空历史。 */
  listFileVersion(
    input: ListWorkspaceFileVersionRequest,
    options?: WorkspaceRequestOptions,
  ): Promise<WorkspacePage<WorkspaceFileVersion>>;
  /** 恢复旧内容形成新的当前版本；请求的版本恢复或原子条件写入不受支持时明确拒绝。 */
  restoreFileVersion(
    input: RestoreWorkspaceFileVersionRequest,
    options?: WorkspaceRequestOptions,
  ): Promise<WorkspaceFile>;
}

// #endregion

// #region Execution

/** `cwd` 相对已解析的工作区根，仅决定启动目录。 */
export type ExecuteWorkspaceCommandRequest = { workspaceId: string; cwd?: string; command: string; timeoutMs?: number };
export type WorkspaceCommandResult = { exitCode: number; stdout: string; stderr: string; truncated?: boolean };

export interface IWorkspaceExecutionService {
  /** 在绑定后端执行；远程后端离线则不可用，不换主机或回退到服务宿主。 */
  executeCommand(
    input: ExecuteWorkspaceCommandRequest,
    options?: WorkspaceRequestOptions,
  ): Promise<WorkspaceCommandResult>;
}

// #endregion
