import { createPerformanceClient } from './api/client.js';
import { mountPerformance } from './app.js';

const embedded = new URLSearchParams(location.search).get('embedded') === '1';
const client = embedded ? createPerformanceClient({
    workspaceRole: JSON.parse(sessionStorage.getItem('cabin.user') || 'null')?.role_code || '',
    accessToken: () => sessionStorage.getItem('cabin.access_token'),
}) : createPerformanceClient();

mountPerformance(document.body, client);
