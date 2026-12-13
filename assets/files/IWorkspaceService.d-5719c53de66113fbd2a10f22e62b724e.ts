export type WorkspaceRequestOptions = { signal?: AbortSignal };
export type WorkspacePageRequest = { cursor?: string; limit?: number };
export type WorkspacePage<T> = { items: readonly T[]; nextCursor?: string };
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
  /** 调整目录绑定，不隐式复制或删除文件。 */
  moveWorkspace(input: MoveWorkspaceRequest, options?: WorkspaceRequestOptions): Promise<WorkspaceInfo>;
}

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

export type ExecuteWorkspaceCommandRequest = { workspaceId: string; cwd?: string; command: string; timeoutMs?: number };
export type WorkspaceCommandResult = { exitCode: number; stdout: string; stderr: string; truncated?: boolean };

export interface IWorkspaceExecutionService {
  /** 在当前工作区的执行后端运行，不回退到服务宿主。 */
  executeCommand(
    input: ExecuteWorkspaceCommandRequest,
    options?: WorkspaceRequestOptions,
  ): Promise<WorkspaceCommandResult>;
}
