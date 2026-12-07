---
title: Workspace Service
tags:
  - Design
  - Interface
---

# Workspace Service

Workspace 是可寻址、可授权的文件根。管理接口解析工作区和后端绑定；文件与命令操作各有自己的契约。[Workspace Schema](../schema/workspace/README.md)

| type      | for                                                       |
| --------- | --------------------------------------------------------- |
| `Virtual` | 虚拟文件系统，可接 Just Bash 等模拟执行器，不启动真实进程 |
| `Cloud`   | 平台托管的 sandbox，可提供真实文件系统和命令执行          |
| `Remote`  | 受管主机上的授权目录，沿用 `Private` 和主机访问授权       |

## 管理与绑定

```ts
type WorkspaceRequestOptions = { signal?: AbortSignal };
type WorkspacePageRequest = { cursor?: string; limit?: number };
type WorkspacePage<T> = { items: readonly T[]; nextCursor?: string };
type WorkspaceBackend = { type: 'Virtual' | 'Cloud' } | { type: 'Remote'; hostId: string };
type WorkspaceOwner = { type: 'User' | 'Team' | 'ServiceAccount'; id: string };

type WorkspaceInfo = {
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

type CreateWorkspaceRequest = { key?: string; title: string; path?: string } & (
  | { parentId: string; backend?: never; owner?: never }
  | { parentId?: never; backend?: WorkspaceBackend; owner?: WorkspaceOwner }
);
type GetWorkspaceRequest = { workspaceId: string };
type ListWorkspaceRequest = WorkspacePageRequest & { parentId?: string | null };
type MoveWorkspaceRequest = { workspaceId: string; revision: number; parentId: string | null; path: string | null };

interface IWorkspaceService {
  createWorkspace(input: CreateWorkspaceRequest, options?: WorkspaceRequestOptions): Promise<WorkspaceInfo>;
  getWorkspace(input: GetWorkspaceRequest, options?: WorkspaceRequestOptions): Promise<WorkspaceInfo | undefined>;
  listWorkspace(input?: ListWorkspaceRequest, options?: WorkspaceRequestOptions): Promise<WorkspacePage<WorkspaceInfo>>;
  /** 调整目录绑定，不隐式复制或删除文件。 */
  moveWorkspace(input: MoveWorkspaceRequest, options?: WorkspaceRequestOptions): Promise<WorkspaceInfo>;
}
```

- 根工作区默认归调用主体，指定其他归属需额外授权，未指定后端时用 `Virtual`。子工作区继承父后端和归属。移动时用 `revision` 防止覆盖并发修改，还要校验父子归属、循环和授权根；跨后端迁移不属于 `moveWorkspace`。
- `WorkspaceInfo.path` 是绑定位置，相对父工作区或后端授权根。下面文件接口的 `path` 相对**已经解析出的当前工作区根**，客户端不传物理路径。后端须在实际访问时约束解析后的路径，包括符号链接；仅检查字符串格式不够。

## 文件与执行

```ts
type WorkspaceFileRef = { workspaceId: string; path: string };
type WorkspaceFile = { path: string; kind: 'File' | 'Directory'; size?: number; etag?: string };
type ListWorkspaceFileRequest = WorkspacePageRequest & { workspaceId: string; directory?: string };
type ReadWorkspaceFileRequest = WorkspaceFileRef & { versionId?: string };
type WriteWorkspaceFileRequest = WorkspaceFileRef & { content: Uint8Array; ifMatch?: string };
type ListWorkspaceFileVersionRequest = WorkspaceFileRef & WorkspacePageRequest;
type RestoreWorkspaceFileVersionRequest = WorkspaceFileRef & { versionId: string; ifMatch?: string };
type WorkspaceFileVersion = { id: string; createdAt: string; size?: number };

interface IWorkspaceFileService {
  listFile(input: ListWorkspaceFileRequest, options?: WorkspaceRequestOptions): Promise<WorkspacePage<WorkspaceFile>>;
  readFile(
    input: ReadWorkspaceFileRequest,
    options?: WorkspaceRequestOptions,
  ): Promise<{ file: WorkspaceFile; content: Uint8Array }>;
  writeFile(input: WriteWorkspaceFileRequest, options?: WorkspaceRequestOptions): Promise<WorkspaceFile>;
  listFileVersion(
    input: ListWorkspaceFileVersionRequest,
    options?: WorkspaceRequestOptions,
  ): Promise<WorkspacePage<WorkspaceFileVersion>>;
  restoreFileVersion(
    input: RestoreWorkspaceFileVersionRequest,
    options?: WorkspaceRequestOptions,
  ): Promise<WorkspaceFile>;
}

type ExecuteWorkspaceCommandRequest = { workspaceId: string; cwd?: string; command: string; timeoutMs?: number };
type WorkspaceCommandResult = { exitCode: number; stdout: string; stderr: string; truncated?: boolean };

interface IWorkspaceExecutionService {
  /** 在当前工作区的执行后端运行，不回退到服务宿主。 */
  executeCommand(
    input: ExecuteWorkspaceCommandRequest,
    options?: WorkspaceRequestOptions,
  ): Promise<WorkspaceCommandResult>;
}
```

- 文件版本由存储后端提供，恢复旧版本会形成新的当前版本。`ifMatch` 比较当前文件的 ETag，不比较工作区 `revision`。不支持版本或原子条件写入时明确返回不支持，不静默覆盖。
- `cwd` 与文件路径使用同一个工作区边界。文件读取、写入、命令执行和交互终端分别授权；`Ready` 不表示已有进程，也不表示具备执行权限。`Remote` 离线时返回不可用，不换一台机器执行；客户端断开也不保证命令已停止。
- 这里的文件接口适用于小文件；大文件传输与交互终端可另定义流式协议。Workflow 从工作区取源码时使用冻结的文件快照，不用可变目录当运行版本。
