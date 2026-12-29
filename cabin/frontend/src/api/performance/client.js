// The same assets also run on the standalone performance service.
const context = new URL('../', location.href);
const embedded = new URLSearchParams(location.search).get('embedded') === '1';
export const workspaceRole = embedded ? readWorkspaceRole() : null;

function readWorkspaceRole() {
    try {
        return JSON.parse(sessionStorage.getItem('cabin.user') || 'null')?.role_code || '';
    } catch {
        return '';
    }
}

function fetchPerformance(url, options = {}) {
    const headers = new Headers(options.headers);
    if (embedded) {
        const token = sessionStorage.getItem('cabin.access_token');
        if (token) headers.set('Authorization', 'Bearer ' + token);
    }
    return fetch(url, { ...options, headers, cache: 'no-store' });
}
export async function request(path, params = {}, body, key) {
    const url = new URL('api/v1/' + path, context);
    for (const [k, v] of Object.entries(params)) {
        if (v !== '' && v != null) url.searchParams.set(k, v);
    }
    const options = { cache: 'no-store' };
    if (body) {
        options.method = 'POST';
        options.headers = { 'Content-Type': 'application/json', 'Idempotency-Key': key || crypto.randomUUID() };
        options.body = JSON.stringify(body);
    }
    const response = await fetchPerformance(url, options);
    const data = await response.json().catch(() => null);
    if (!response.ok) {
        const hint = response.status === 403 ? '当前账号无权查看这个范围' : '请求失败，请稍后重试';
        const error = new Error(data?.message || hint);
        error.code = data?.code;
        throw error;
    }
    return data;
}

export async function exportResults(filters) {
    const response = await request('exports/results', {}, { format: 'CSV', filters });
    const task = await request('export-tasks/' + encodeURIComponent(response.task_id));
    if (!task.download_url || task.status !== 'SUCCEEDED') throw new Error('暂时无法下载，请稍后再试');
    const file = await fetchPerformance(new URL(task.download_url.slice(1), context));
    if (!file.ok) {
        const data = await file.json().catch(() => null);
        const error = new Error(data?.message || '下载授权已失效，请重新导出');
        error.code = data?.code;
        throw error;
    }
    const anchor = document.createElement('a');
    anchor.href = URL.createObjectURL(await file.blob());
    anchor.download = 'performance-' + task.version_id + '.csv';
    anchor.click();
    setTimeout(() => URL.revokeObjectURL(anchor.href), 30000);
}
