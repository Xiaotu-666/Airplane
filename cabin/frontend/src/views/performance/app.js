const html = value => String(value ?? '—').replace(/[&<>"']/g, c => ({
    '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;'
})[c]);
const icons = {
    dashboard: 'M3 3h7v7H3zM14 3h7v7h-7zM3 14h7v7H3zM14 14h7v7h-7z',
    jobs: 'M5 5H3v16h18V5h-2M8 3h8v4H8zM7 12l1.5 1.5L11 11m3 1h3M7 17h10',
    results: 'M3 4h18v16H3zM3 9h18M3 14h18M9 9v11',
    rankings: 'M3 20V10h6v10m0 0V4h6v16m0 0v-7h6v7M2 20h20',
    sources: 'M13 3H4v18h10M13 3v6h6l-6-6ZM8 9h1m-1 4h2m-2 4h1M20 16a4 4 0 1 1-8 0 4 4 0 0 1 8 0m-1 3 3 3',
    refresh: 'M20 10a8 8 0 1 0-2 8m2-14v6h-6',
    export: 'M12 3v12m-5-5 5 5 5-5M4 16v5h16v-5',
    users: 'M15 8a4 4 0 1 1-8 0 4 4 0 1 1 8 0M3 20v-1a6 6 0 0 1 6-5h4c3 0 6 2 6 6m-1-15q5 3 0 6m1 3q3 1 3 5',
    mean: 'M3 18l6-7 4 4 8-10m-6 0h6v6',
    high: 'M12 3v18M4 11l8-8 8 8', low: 'M12 3v18M4 13l8 8 8-8',
    plus: 'M5 12h14M12 5v14', right: 'M9 5l7 7-7 7', left: 'M15 5l-7 7 7 7',
    close: 'M5 5l14 14M5 19 19 5', search: 'M17 10a7 7 0 1 1-14 0 7 7 0 1 1 14 0m-2 5 6 6',
};
const icon = k => `<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="${icons[k]}"/></svg>`;
const views = {dashboard:'统计看板', jobs:'核算任务', results:'绩效查询', rankings:'群体排名', sources:'得分明细'};
const groups = {MANAGER:'乘务长', CABIN:'两舱乘务员', CREW:'乘务员', PROBATION:'见习乘务员', TRAINEE:'乘务学员'};
const labels = {PUBLICIZED:'公示中', FINALIZED:'已归档', SUPERSEDED:'历史公示', CALCULATED:'候选', STALE:'已过期',
    PENDING:'排队中', RUNNING:'核算中', SUCCEEDED:'已完成', FAILED:'失败',
    INPUT:'读取输入', QUEUED:'排队', SNAPSHOTS:'读取快照', AGGREGATING:'汇总中', FINISHED:'结束',
    SAFETY:'安全管理', SERVICE:'服务品质', FLIGHT_OPERATION:'航班运行', FLIGHT_PERFORMANCE:'航班表现',
    ATTENDANCE:'生产与出勤', COST:'创效及节支', CONDUCT:'作风', TRAINING:'训练管理', CONTRIBUTION:'其他贡献', UNCLASSIFIED:'未分类'};
const colors = {A:'#12aa90', B:'#4783f9', C:'#9cbdfd', D:'#f5b640', E:'#f17971'};
const label = (k, names = labels) => html(names[k] || k);
const date = iso => new Date(iso).toLocaleString('zh-CN', {timeZone:'Asia/Shanghai',hour12:false});
const period = p => html(p?.replace('-H1',' 上半年').replace('-H2',' 下半年').replace('-Y',' 全年').replace(/^(\d+)-(\d+)$/, '$1 年 $2 月'));
const previewTeam = v => v && !v.publication_id ? v.requested_team_id : null;
const scope = v => previewTeam(v) || (v.scope_type === 'ALL' ? '全公司' : v.scope_id);
const versionName = v => `${html(scope(v))} · V${v.version} · ${label(v.publication_status || v.calc_status)}`
    + (v.publication_id && v.calc_status === 'STALE' ? ' · 已过期' : '');
const isMonthly = p => /^\d{4}-\d{2}$/.test(p);
const options = (pairs, active) => pairs.map(([v, name]) => `<option value="${html(v)}" ${v === active ? 'selected' : ''}>${name}</option>`).join('');
const button = (action, name, kind='', glyph='') => `<button type="button" class="${kind}" data-action="${action}">${glyph ? icon(glyph) : ''}${name}</button>`;
const empty = text => `<div class="empty">${text}</div>`;
const grade = name => name ? `<span class="grade ${name}">${name}</span>` : '—';
const grades = Object.keys(colors);
export function mountPerformance(root, {request, exportResults, workspaceRole}, initialView = 'dashboard') {
const $ = selector => root.querySelector(selector);
const listeners = new AbortController();
const listen = (event, callback) => root.addEventListener(event, callback, {signal:listeners.signal});
const canExport = v => !['AUDITOR','SYSTEM_ADMIN',''].includes(workspaceRole)
    && ['PUBLICIZED','FINALIZED'].includes(v?.publication_status);
const state = {view:initialView, versions:[], periodKey:null, version:null, pinned:false,
    baseVersions:null, filter:{}, page:1, source:null, history:[]};
let refreshId = 0;
let timer, toastTimer;
function toast(text) {
    $('#toast').textContent = text;
    $('#toast').hidden = false;
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => { $('#toast').hidden = true; }, 3600);
}
// Drilldowns, paging and CSV reuse the versions resolved with the dashboard.
function filters() {
    const periodType = isMonthly(state.periodKey) ? 'period_id' : 'cycle_id';
    if (state.baseVersions && !state.pinned) {
        const encoded = Object.entries(state.baseVersions).map(([base,version]) => base+':'+version).join(',');
        return {[periodType]:state.periodKey, base_versions:encoded, ...state.filter};
    }
    if (state.version) return {version_id:state.version.version_id, ...state.filter};
    return {[periodType]:state.periodKey, ...state.filter};
}
function nav() {
    $('nav').innerHTML = Object.entries(views).filter(([view]) => view !== 'jobs'
        || (workspaceRole === null ? state.ctx.scope_type !== 'SELF' : ['TEAM_ASSISTANT','DEPT_REVIEWER'].includes(workspaceRole)))
        .map(([view, name]) => `<button data-nav="${view}" class="${view === state.view ? 'active' : ''}">${icon(view)}${name}</button>`).join('');
    if ($('#crumb')) $('#crumb').textContent = views[state.view];
    const profile = $('#profile');
    if (profile) profile.innerHTML = `<span class="avatar">${html(state.ctx.operator[0].toUpperCase())}</span><div>${html(state.ctx.operator)}<small>${html(scope(state.ctx))}</small></div>`;
    $('#refresh').innerHTML = button('reload','刷新数据','quiet','refresh');
}
function versionControls() {
    const periods = [...new Set(state.versions.map(v => v.period_key))];
    if (!state.periodKey) return '';
    const current = state.pinned ? state.version.version_id : '';
    const auto = state.baseVersions ? '各基地当前公示'
        : !state.pinned && state.version ? '自动 · ' + versionName(state.version) : '自动匹配';
    const choices = state.versions.filter(v => v.period_key === state.periodKey).map(v => [v.version_id, versionName(v)]);
    return `<select id="period" aria-label="考核周期">${options(periods.map(p => [p, period(p)]), state.periodKey)}</select>
        <select id="version" aria-label="核算版本">${options([['',auto],...choices], current)}</select>`;
}
function heading() {
    const jobs = state.view === 'jobs';
    const controls = jobs ? button('new','发起核算','primary','plus') : state.source ? ''
        : versionControls() + (canExport(state.version) ? button('export','导出结果','primary','export') : '');
    return `<div class="heading"><h1>${views[state.view]}</h1><div class="controls">${controls}</div></div>`;
}
function filterBar() {
    const f = state.filter;
    const select = (field, hint, choices) => `<select name="${field}" aria-label="${hint}">${options([['', hint],...Object.entries(choices)], f[field])}</select>`;
    const input = (field, hint, lock) => `<input name="${field}" value="${html(lock || f[field] || '')}" placeholder="${hint}" aria-label="${hint}" maxlength="64" ${lock ? 'disabled' : ''}>`;
    const locked = type => state.ctx.scope_type === type ? state.ctx.scope_id : '';
    const fixed = state.pinned ? state.version : null;
    return `<form id="filters" class="filters">${input('base_id','基地编号', locked('BASE') || (fixed?.scope_type === 'BASE' ? fixed.scope_id : ''))}
        ${input('team_id','队别编号',locked('TEAM') || previewTeam(fixed))}
        ${input('employee_id','员工编号',locked('SELF'))}
        ${select('qualification','全部资格',groups)}${select('group_code','全部群体',groups)}
        ${select('grade','全部等级',Object.fromEntries(grades.map(g => [g,g+' 级'])))}
        ${select('status','参评状态',{PARTICIPATING:'已参评',NOT_PARTICIPATING:'不参评'})}
        <button class="light">${icon('search')}筛选</button>${button('reset','重置','quiet')}</form>`;
}
function scopeSummary(applied) {
    const area = [];
    if (applied.base_id) area.push('基地 ' + applied.base_id);
    if (applied.team_id) area.push('队别 ' + applied.team_id);
    if (applied.employee_id) area.push('员工 ' + applied.employee_id);
    if (!area.length) area.push('全公司');
    const f = state.filter;
    if (f.qualification) area.push('资格 ' + groups[f.qualification]);
    if (f.group_code) area.push('群体 ' + groups[f.group_code]);
    if (f.grade) area.push(f.grade + ' 级');
    if (f.status) area.push(f.status === 'PARTICIPATING' ? '已参评' : '不参评');
    if (f.event_category) area.push(labels[f.event_category] || f.event_category);
    const initiator = applied.version.requested_team_id;
    return `<div class="scope-summary" aria-live="polite">
        <span>${state.view === 'dashboard' ? '统计范围' : '查询范围'} <strong>${html(area.join(' · '))}</strong></span>
        ${initiator && !state.baseVersions ? `<span>发起队别 ${html(initiator)}</span>` : ''}
        ${canExport(applied.version) ? '' : '<span>仅供查看，正式导出需选择有效公示版或归档版</span>'}
    </div>`;
}
function trendChart(trend) {
    const rows = trend.filter(t => t.average_score != null);
    if (!rows.length) return empty('所选范围暂无参评数据');
    const values = rows.map(r => Number(r.average_score));
    const min = Math.min(...values), max = Math.max(...values);
    const step = Math.max(0.1, Math.ceil((max-min) * 10 / 3) / 10);
    const bottom = Math.floor(((max+min)/2 - 2 * step)*100)/100;
    const x = i => rows.length === 1 ? 320 : 58 + i * 548 / (rows.length - 1);
    const y = val => 195 - 160*(val-bottom)/(4*step);
    const grid = Array.from({length:5},(_, i) => {
        const point = bottom + i*step;
        return `<path d="M50 ${y(point)}H623" stroke="#e5eaf3" stroke-dasharray="4 4"/><text x="42" y="${y(point)+4}" text-anchor="end">${point.toFixed(2)}</text>`;
    }).join('');
    const line = values.map((v,i) => `${i ? 'L':'M'}${x(i)} ${y(v)}`).join(' ');
    return `<svg class="trend" viewBox="0 0 636 230" role="group" aria-label="月均分折线图">
      <defs><linearGradient id="sky" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#4c86fd" stop-opacity=".22"/><stop offset="1" stop-color="#4c86fd" stop-opacity=".01"/></linearGradient></defs>
      ${grid}<path d="${line} V195 H${x(0)} Z" fill="url(#sky)"/><path d="${line}" fill="none" stroke="#326bea" stroke-width="2.8" stroke-linejoin="round"/>
      ${rows.map((r,i) => `<g class="trend-point" role="button" tabindex="0" data-trend-period="${html(r.period_id)}"
        data-trend-version="${html(r.version_id || '')}" aria-label="${html(r.period_id)} · ${html(r.average_score)} 分 · ${html(r.participant_count)} 人">
        <circle class="trend-hit" cx="${x(i)}" cy="${y(values[i])}" r="13" fill="transparent"/>
        <circle cx="${x(i)}" cy="${y(values[i])}" r="4" stroke="#326bea" stroke-width="2.4" fill="white"/>
        <text x="${x(i)}" y="${y(values[i])-12}" text-anchor="middle" class="point">${r.average_score}</text>
        <text x="${x(i)}" y="218" text-anchor="middle">${html(r.period_id.slice(5))}月</text></g>`).join('')}</svg>
      <div class="trend-links" aria-label="按月份查看绩效明细">${rows.map(r => `<button type="button" class="quiet link"
        data-trend-period="${html(r.period_id)}" data-trend-version="${html(r.version_id || '')}"
        title="${html(r.period_id)} · ${html(r.participant_count)} 人">${html(r.period_id.slice(5))}月 ${html(r.average_score)}</button>`).join('')}</div>`;
}
function distribution(data) {
    let from = 0;
    const parts = grades.map(g => {
        const prev = from;
        from += data.grade_counts[g] * 100 / (data.participant_count || 1);
        return `${colors[g]} ${prev}% ${from}%`;
    });
    const legend = grades.map(g => `<button data-grade="${g}" title="查看 ${g} 级人员"><i style="background:${colors[g]}"></i>${g} 级
        <b>${data.grade_counts[g]}</b><span>${(data.grade_counts[g]*100/(data.participant_count || 1)).toFixed(1)}%</span></button>`).join('');
    return `<div class="distribution"><div class="ring" style="background:${from ? 'conic-gradient('+parts.join(',')+')':'#edf1f7'}"><div><strong>${data.participant_count}</strong>参评人数</div></div><div class="legend">${legend}</div></div>`;
}
function stats(data) {
    const items = [['users','参评人数',data.participant_count,'人'],['mean','平均分',data.average_score,'分'],
        ['high','最高分',data.highest_score,'分'],['low','最低分',data.lowest_score,'分']];
    const cards = items.map(([glyph, name, value, unit]) => `<div class="panel metric"><div><span>${name}</span>
        <strong>${value ?? '—'}<small>${value != null ? unit : ''}</small></strong></div><span class="symbol ${glyph}">${icon(glyph)}</span></div>`).join('');
    const counts = data.categories;
    const categories = counts.map(c => `<button class="bar quiet" type="button" data-category="${html(c.category)}">
        <span>${label(c.category)}</span><span class="bar-track"><i style="width:${c.count*100/counts[0].count}%"></i></span><b>${c.count}</b></button>`).join('');
    const indicators = [['event','待审核事件',data.pending_events],['workflow','待处理申诉',data.pending_appeals],
        ['personnel','派驻人员',data.assigned_employee_count]].map(([service,name,count]) =>
        `<div>${name} <b>${count ?? '—'}</b><small>${count == null ? '暂无对应范围数据' : html(date(data.indicator_times[service]))}</small></div>`).join('');
    return `<div class="metrics">${cards}</div><div class="grid">
      <article class="panel"><h2>月度平均分趋势<small>${isMonthly(state.version.period_key) ? '同范围近 12 个月' : '按周期月度版本'}</small></h2>${trendChart(data.trend)}</article>
      <article class="panel"><h2>等级分布<small>点击等级查看人员</small></h2>${distribution(data)}</article>
      <article class="panel group-panel"><h2>基地与群体${button('rankings','全部排名 →','quiet link')}</h2>
      ${table(['归属基地','排名群体','参评人数','平均分',''],data.groups.map(g => `<tr><td>${html(g.base_id)}</td><td>${label(g.group_code,groups)}</td><td>${g.participant_count}</td><td><b>${g.average_score}</b></td><td><button class="quiet link" data-base="${html(g.base_id)}" data-group="${html(g.group_code)}">查看排名</button></td></tr>`))}</article>
      <article class="panel"><h2>计分事件类别<small>单位 · 笔</small></h2>${categories || empty('该版本没有可用的事件分类')}</article>
    </div>${state.ctx.scope_type === 'SELF' ? '' : `<div class="panel indicators">${indicators}</div>`}
    <div class="note">不参评 ${data.excluded_count} 人 · 平均分仅计参评人员 · 刷新于 ${html(date(data.refreshed_at))}（上海时间）</div>`;
}

function table(head, rows) {
    if (!rows.length) return empty('当前范围没有匹配记录');
    return `<div class="scroll"><table><thead><tr>${head.map(name => '<th>'+name+'</th>').join('')}</tr></thead><tbody>${rows.join('')}</tbody></table></div>`;
}
function pager(data) {
    const last = Math.max(1, Math.ceil(data.total / data.page_size));
    return `<footer>共 ${data.total} 条<span></span>
        <button data-page="${data.page-1}" aria-label="上一页" ${data.page === 1 ? 'disabled':''}>${icon('left')}</button>
        ${data.page} / ${last}<button data-page="${data.page+1}" aria-label="下一页" ${data.page >= last ? 'disabled':''}>${icon('right')}</button></footer>`;
}
const detailLink = id => `<button class="link quiet" data-detail="${html(id)}">得分明细</button>`;
function listing(data) {
    const rank = state.view === 'rankings', monthly = isMonthly(state.version.period_key);
    const cols = rank ? ['基地名次','员工编号','归属基地','队别','排名群体','总分','飞行分钟','群体人数','等级','']
        : ['员工编号','归属基地','队别','人员资格',...(monthly ? ['事件分','全勤分','裸分'] : ['工作月','裸分合计','奖励']),
           '总分','名次 / 人数','等级',''];
    const rows = data.items.map(r => {
        const info = [html(r.employee_id),html(r.base_id),html(r.team_id)];
        const score = `<b>${r.total_score ?? '不参评'}</b>`;
        const cells = rank ? [r.rank_no ?? '—',...info,label(r.group_code, groups),score,r.flight_minutes,r.group_size ?? '—']
            : [...info,label(r.qualification, groups),...(monthly ? [r.event_points, r.attendance_points,r.raw_score]
                : [r.work_months,r.raw_sum,r.bonus]),score,r.rank_no ? r.rank_no+' / '+r.group_size : '—'];
        return `<tr>${cells.map(c => '<td>'+(c ?? '—')+'</td>').join('')}<td>${grade(r.grade)}</td><td>${detailLink(r.result_id)}</td></tr>`;
    });
    return `<article class="panel list"><h2>${rank ? '完整基地群体排名' : state.view === 'sources' ? '选择员工查看得分构成' : '核算结果'}
      <small>按原基地排名 · 筛选不重排</small></h2>${table(cols,rows)}${pager(data)}</article>`;
}
function jobList(data) {
    const rows = data.items.map(r => `<tr>
        <td><b>${period(r.period_key)}</b><small>${r.operation === 'MONTHLY' ? '月度核算':'周期汇总'}</small></td>
        <td>${html(scope(r))}<small>${r.requested_team_id ? html(r.scope_id):''}</small></td>
        <td><span class="tag ${r.status}">${label(r.status)}</span></td>
        <td class="wrap">${html(r.failure_message || labels[r.stage] || r.stage)}<small>${html(r.failure_code || '')}</small></td>
        <td>${html(date(r.created_at))}</td><td><details><summary>任务信息</summary>任务 ID<br>${html(r.task_id)}<br>跟踪 ID<br>${html(r.trace_id)}</details></td>
        <td>${r.version_id ? `<button class="link quiet" data-result="${html(r.version_id)}">查看 V${r.version}</button>` : '—'}</td></tr>`);
    return `<article class="panel list">${table(['核算周期','发起范围','任务状态','阶段 / 原因','发起时间','追踪','结果'],rows)}${pager(data)}</article>`;
}
function evidence(data) {
    const r = data.result;
    const items = data.items.map(i => `<tr><td><b>${i.source_type === 'EVENT' ? '已审事件' : '考勤记录'}</b><small>${html(i.source_id)}</small></td>
        <td>${i.rule_id ? html(i.rule_id)+' · '+html(i.rule_version) : '—'}<small>${i.category ? label(i.category) : ''}</small></td>
        <td class="wrap">${html(i.explanation)}</td><td class="wrap">${html(i.source_revision)}${i.appeal_id ? '<small>申诉 '+html(i.appeal_id)+'</small>' : ''}</td>
        <td><b>${html(i.points)}</b></td></tr>`);
    const months = data.months.map(m => `<tr><td>${period(m.period_id)}</td><td>${html(m.raw_score)}</td><td>${m.attendance_points}</td>
        <td>${m.flight_minutes}</td><td><b>${m.total_score ?? '不参评'}</b></td>
        <td class="wrap">${html(m.version_id)}</td><td>${detailLink(m.result_id)}</td></tr>`);
    return `<div class="back">${button('back','返回上一级','quiet link','left')}</div>
      <article class="panel proof">
      <h2>${html(r.employee_id)} ${grade(r.grade)}<small>${period(r.period_id || r.cycle_id)} · V${r.version}</small></h2>
      <p>${label(r.qualification,groups)} · ${html(r.base_id)} · ${html(r.team_id)} · 飞行 ${r.flight_minutes} 分钟</p>
      <div class="formula"><small>${r.period_id ? '月度总分 = 基础分 + 事件净分 + 全勤分' : '周期总分 = 基础分 +（工作月裸分合计 + 周期奖励）÷ 工作月数'}</small>${html(data.formula)}</div>
      <p>${html(data.ranking)}</p><small>版本 ID　${html(r.version_id)}</small>
      ${r.period_id ? `<small>规则集　${html(data.rule_set_version)}　人员快照　${html(data.personnel_snapshot_id)}　事件快照　${html(data.event_snapshot_id)}</small>` : ''}
      </article><article class="panel list"><h2>${months.length ? '月度版本与得分' : '计分来源'}</h2>
      ${months.length ? table(['月份','裸分','全勤分','飞行分钟','总分','月度版本 ID',''],months)
        : table(['来源','规则与版本','计分依据','来源修订','分值'],items) + pager(data)}</article>`;
}

function pick(id, key = state.periodKey) {
    const v = state.versions.find(x => x.version_id === id);
    if (id && !v) return;
    state.periodKey = v?.period_key || key;
    state.pinned = !!v;
    state.version = v || null;
    state.baseVersions = null;
    state.filter = {};
    state.source = null;
    state.page = 1;
    state.history = [];
}
function preferred(list) {
    return list.find(v => ['PUBLICIZED','FINALIZED'].includes(v.publication_status))
        || list.find(v => v.calc_status === 'CALCULATED' && !v.publication_status) || list[0];
}
async function loadContext() {
    const [ctx, versions] = await Promise.all([request('performance/context'), request('result-versions')]);
    state.ctx = ctx;
    state.versions = versions;
    const latest = versions.filter(v => isMonthly(v.period_key)).sort((a,b) => b.period_key.localeCompare(a.period_key));
    const first = latest[0] || versions[0];
    if (!versions.some(v => v.period_key === state.periodKey)) state.periodKey = first?.period_key;
    const retained = versions.find(v => v.version_id === state.version?.version_id);
    state.pinned = state.pinned && !!retained;
    state.version = state.pinned || state.source ? retained : null;
    state.baseVersions = null;
}

function scopeMessage(message) {
    return filterBar() + `<article class="panel">${empty(html(message))}</article>`;
}

async function render(reload=false) {
    const ticket = ++refreshId;
    clearTimeout(timer);
    const target = $('#content');
    target.setAttribute('aria-busy','true');
    try {
        if (!state.ctx || reload) await loadContext();
        if (ticket !== refreshId) return;
        nav();
        let body;
        if (state.view === 'jobs') {
            const jobs = await request('calculations',{page:state.page,page_size:20});
            body = jobList(jobs);
            if (ticket === refreshId && jobs.items.some(t => ['PENDING','RUNNING'].includes(t.status))) {
                timer = setTimeout(() => render(true),1500);
            }
        } else if (!state.periodKey) {
            body = `<article class="panel">${empty(state.ctx.scope_type === 'SELF' ? '暂无已公示的个人绩效' :
                '还没有可查看的核算版本。请先准备人员和事件数据，再发起核算。'+button('jobs','前往核算任务','light','right'))}</article>`;
        } else if (state.source) {
            body = evidence(await request('results/'+encodeURIComponent(state.source)+'/sources',{page:state.page,page_size:20}));
        } else {
            const dashboard = state.view === 'dashboard';
            const path = isMonthly(state.periodKey) ? 'results' : 'results/aggregate';
            const data = dashboard ? await request('dashboard',filters())
                : await request(path,{...filters(),page:state.page,page_size:20});
            if (ticket !== refreshId) return;
            // A publication can change visibility without changing the version ID.
            // Use the metadata read with the rows, even for an explicitly pinned version.
            state.version = data.scope?.version ?? null;
            if (!state.pinned && !state.baseVersions && Object.keys(data.scope?.base_versions || {}).length) {
                state.baseVersions = data.scope.base_versions;
            }
            if (state.version) {
                const index = state.versions.findIndex(v => v.version_id === state.version.version_id);
                if (index < 0) state.versions.unshift(state.version);
                else state.versions[index] = state.version;
            }
            body = state.version ? filterBar() + scopeSummary(data.scope) + (dashboard ? stats(data) : listing(data))
                : scopeMessage('该周期没有匹配的授权结果，请调整筛选条件或指定版本。');
        }
        if (ticket === refreshId) {
            target.innerHTML = heading() + body;
            if (!reload) window.scrollTo(0,0);
        }
    } catch (e) {
        if (ticket !== refreshId) return;
        if (!state.version && state.periodKey && state.view !== 'jobs' && !state.source &&
                ['AMBIGUOUS_SCOPE', 'RESULT_NOT_FOUND'].includes(e.code)) {
            target.innerHTML = heading() + scopeMessage(e.code === 'AMBIGUOUS_SCOPE' ? e.message :
                '该周期没有匹配的授权结果，请调整筛选条件或指定版本。');
        } else {
            target.innerHTML = `<article class="panel error">${html(e.message)} ${button('reset','清除筛选','light')} ${button('reload','重试','primary')}</article>`;
        }
    } finally {
        if (ticket === refreshId) target.removeAttribute('aria-busy');
    }
}
function move(view, filter = state.filter) {
    Object.assign(state, {view, filter, page:1, source:null, history:[]});
    render();
}

function openTrend(point) {
    const currentFilter = {...state.filter};
    const version = state.versions.some(v => v.version_id === point.trendVersion) ? point.trendVersion : '';
    pick(version, point.trendPeriod);
    move('results', currentFilter);
}

const modal = $('#modal');
function calculation() {
    const {ctx} = state;
    const scopes = ctx.scope_type === 'ALL' ? {ALL:'全公司',BASE:'基地',...(ctx.remote ? {TEAM:'队别'} : {})}
        : {[ctx.scope_type]:ctx.scope_type === 'TEAM' ? '本队' : '本基地'};
    const periods = [...ctx.periods].reverse().map(p => [p.period_id,period(p.period_id)]);
    const years = [...new Set(periods.map(([p]) => p.slice(0,4)))];
    const cycles = years.flatMap(y => ['H1','H2','Y'].map(c => [y+'-'+c,period(y+'-'+c)]));
    modal.innerHTML = `<form id="new-job">
      <h2>发起核算${button('close','','quiet','close')}</h2>
      <label>核算类型<select name="kind"><option value="monthly">月度核算</option><option value="aggregate">半年 / 年度汇总</option></select></label>
      <label>考核周期<select name="key"></select></label>
      <label>核算范围<select name="type">${options(Object.entries(scopes),ctx.scope_type)}</select></label>
      <label id="area">范围编号<input name="scope" required maxlength="64" value="${html(ctx.scope_id)}"></label>
      <div id="dependencies"></div><div id="error" role="alert"></div>
      <div class="controls">${button('close','取消')}<button class="primary" id="submit">提交任务</button></div>
    </form>`;
    const form = $('#new-job'), f = form.elements;
    const dependencies = $('#dependencies'), submit = $('#submit'), error = $('#error');
    let revision = 0, loading, ready = false, submitting = false;
    async function update(event) {
        const current = ++revision;
        clearTimeout(loading);
        ready = false;
        submit.disabled = true;
        error.textContent = '';
        if (f.kind.value === 'monthly') {
            dependencies.textContent = (ctx.remote ? '使用人员和事件快照' : '使用已登记的本地输入快照')
                + (f.type.value === 'TEAM' ? '，按所属完整基地计算排名。' : '。');
            ready = true;
            submit.disabled = submitting;
            return;
        }
        const cycle = f.key.value, scopeId = f.scope.value.trim();
        if (!cycle || !scopeId) {
            dependencies.textContent = '请先选择周期并填写范围编号。';
            return;
        }
        dependencies.textContent = '正在核对可汇总的月度版本…';
        if (event?.target === f.scope) {
            loading = setTimeout(update, 250);
            return;
        }
        let versions;
        try {
            versions = await request('calculations/aggregate-inputs',
                {cycle_id:cycle, scope_type:f.type.value, scope_id:scopeId});
        } catch (e) {
            if (current === revision) {
                dependencies.textContent = '';
                error.textContent = e.message;
            }
            return;
        }
        if (current !== revision || !form.isConnected) return;
        const first = cycle.endsWith('H2') ? 7 : 1;
        const months = Array.from({length:cycle.endsWith('Y') ? 12 : 6},
            (_, i) => cycle.slice(0,4) + '-' + String(first + i).padStart(2,'0'));
        const inputs = months.map(month => {
            const choices = versions.filter(v => v.period_key === month);
            return `<label>${period(month)}<select required name="month">${choices.length ?
                options(choices.map(v => [v.version_id,versionName(v)]), preferred(choices).version_id)
                : '<option value="">缺少可用月度版本</option>'}</select></label>`;
        }).join('');
        dependencies.innerHTML = `<p>可使用公示中、已归档或本人有权使用的候选版本。</p>${inputs}`;
        ready = form.checkValidity();
        if (!ready) error.textContent = '部分月份缺少可用版本，请先完成月度核算或等待公示。';
        submit.disabled = !ready || submitting;
    }
    function setType() {
        f.scope.value = ctx.scope_type === 'ALL' && f.type.value !== 'ALL' ? '' : ctx.scope_id;
        $('#area').hidden = f.type.value === 'ALL';
        f.scope.readOnly = ctx.scope_type !== 'ALL' || f.type.value === 'ALL';
        f.scope.placeholder = f.type.value === 'BASE' ? 'BASE-01' : 'TEAM-01-01';
        update();
    }
    function setPeriod() {
        f.key.innerHTML = options(f.kind.value === 'monthly' ? periods : cycles, state.periodKey);
        update();
    }
    f.kind.onchange = setPeriod;
    f.key.onchange = update;
    f.type.onchange = setType;
    f.scope.oninput = update;
    setPeriod();
    setType();
    let key = crypto.randomUUID();
    form.oninput = () => { key = crypto.randomUUID(); };
    form.onsubmit = async event => {
        event.preventDefault();
        if (!ready || submitting) return;
        const body = {scope_type:f.type.value,scope_id:f.scope.value.trim()};
        if (f.kind.value === 'monthly') {
            body.period_id = f.key.value;
            body.rule_set_version = ctx.periods.find(p => p.period_id === f.key.value).rule_set_version;
        } else {
            body.cycle_id = f.key.value;
            body.monthly_version_ids = new FormData(form).getAll('month');
        }
        submitting = true;
        submit.disabled = true;
        try {
            await request('calculations/'+f.kind.value,{},body,key);
            modal.close();
            state.page = 1;
            toast('核算任务已提交');
            await render(true);
        } catch (e) {
            error.textContent = e.message;
        } finally {
            submitting = false;
            submit.disabled = !ready;
        }
    };
    modal.showModal();
}

listen('change', event => {
    const {id,value} = event.target;
    if (id !== 'period' && id !== 'version') return;
    if (id === 'period') pick('', value);
    else pick(value);
    render();
});
listen('submit', event => {
    if (event.target.id !== 'filters') return;
    event.preventDefault();
    const next = Object.fromEntries([...new FormData(event.target)].map(([k,v]) => [k,v.trim()]).filter(([,v]) => v));
    if (!state.pinned && ['base_id','team_id','employee_id'].some(k => next[k] !== state.filter[k])) {
        state.version = null;
        state.baseVersions = null;
    }
    state.filter = next;
    state.page = 1;
    render();
});
listen('click', async event => {
    const point = event.target.closest('[data-trend-period]');
    if (point) { openTrend(point.dataset); return; }
    const b = event.target.closest('button');
    if (!b) return;
    const d = b.dataset;
    if (d.nav) move(d.nav);
    if (d.grade) move('results',{...state.filter,grade:d.grade});
    if (d.group) move('rankings',{...state.filter,group_code:d.group,base_id:d.base});
    if (d.category) move('results',{...state.filter,event_category:d.category});
    if (d.result) {
        // A task can finish just after the version selector has loaded.
        if (!state.versions.some(v => v.version_id === d.result)) {
            try { await loadContext(); } catch (e) { toast(e.message); return; }
        }
        if (!state.versions.some(v => v.version_id === d.result)) {
            toast('该版本不在可查看范围内');
            return;
        }
        pick(d.result);
        move('results');
    }
    if (d.page) { state.page = Number(d.page); render(); }
    if (d.detail) {
        state.history.push({view:state.view,page:state.page,source:state.source});
        Object.assign(state,{view:'sources',source:d.detail,page:1});
        render();
    }
    switch (d.action) {
        case 'jobs': case 'rankings': move(d.action); break;
        case 'new': calculation(); break;
        case 'close': modal.close(); break;
        case 'reload': render(true); break;
        case 'back': Object.assign(state,state.history.pop()); render(); break;
        case 'reset':
            if (!state.pinned) {
                state.version = null;
                state.baseVersions = null;
            }
            move(state.view,{});
            break;
        case 'export':
            if (!canExport(state.version)) return;
            b.disabled = true;
            try { await exportResults(filters()); toast('已导出当前版本的全部筛选结果'); }
            catch (e) {
                toast(e.message);
                if (e.code === 'RESULT_NOT_EXPORTABLE') await render(true);
            }
            finally { b.disabled = false; }
            break;
    }
});
listen('keydown', event => {
    const point = event.target.closest('.trend-point');
    if (point && (event.key === 'Enter' || event.key === ' ')) {
        event.preventDefault();
        openTrend(point.dataset);
    }
});
render();
return () => {
    listeners.abort();
    refreshId++;
    clearTimeout(timer);
    clearTimeout(toastTimer);
    modal.close();
};
}
