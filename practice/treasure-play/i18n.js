const viewerMessages = {
  zh: {
    title:'遗迹夺宝', subtitle:'抢先拿到宝藏，避开小偷，从遗迹撤离。',
    language:'语言', importTrace:'导入轨迹', watch:'观看当前对局', stopWatching:'暂停跟随',
    map:'遗迹地图', chooseReplay:'切换回放', currentGame:'当前对局', winReplay:'胜局回放', lossReplay:'败局回放',
    start:'开局', player:'玩家', thief:'小偷', end:'结算', treasure:'宝藏', oneWay:'→ 单向', planned:'小偷规划路线',
    focusRoutes:'只看当前路线', allRoutes:'显示全部通道', mapHint:'左右滑动查看地图',
    timeline:'行动时间线', prev:'上一步', next:'下一步', play:'播放', pause:'暂停',
    state:'场上情况', changes:'行动变化', remainingPlan:'小偷的剩余计划',
    topology:(rooms,both,one) => `${rooms} 间房 · ${both} 条双向 · ${one} 条单向`,
    playerNumber:id => `玩家 ${id}`, carrier:id => `${id} 号玩家持有`, playerHas:'玩家持有', thiefHas:'小偷持有',
    opening:'新一局', playerAction:'玩家行动', thiefAction:'小偷行动', replan:'重新规划', finished:'对局结束',
    victory:'夺宝成功', defeat:'撤离失败', chase:'小偷开始追捕', playerPickup:'玩家拿到宝藏', thiefPickup:'小偷抢走宝藏',
    thiefReplan:'小偷重新规划', step:n => `第 ${n} 局`,
    escapedWithTreasure:room => `宝藏已从${room}带出。`,
    sealed:'出口已封闭，宝藏没能带出来。', thiefEscaped:'小偷带着宝藏离开了遗迹。',
    caught:room => `持宝者在${room}被小偷抓住。`,
    pickedUp:(who,room) => `${who}在${room}拿到了宝藏。`,
    moveDetail:(id,from,to) => `${id} 号玩家 · ${from} → ${to}`,
    handedOver:(from,to) => `${from} 号玩家将宝藏交给 ${to} 号玩家。`,
    playerPosition:'玩家位置', thiefPosition:'小偷位置', ownership:'宝藏归属', inventory:'玩家背包',
    thiefGoal:'小偷目标', result:'游戏结果', doorCountdown:'封门倒计时',
    empty:'空', none:'无', ended:'已结束', pending:'未触发', rounds:n => `${n} 轮`,
    playing:'进行中', won:'玩家获胜', lost:'玩家失败',
    planChange:(before,after,same) => `剩余计划　${before} 步 → ${after} 步${same ? '（动作已替换）' : ''}`,
    unchanged:'游戏状态未变', initialState:'开局状态', chaseCancelled:'玩家已撤离，追捕取消。',
    matchEnded:'本局结束。', awaitingAction:'等待行动',
    replayWon:'实战回放 · 小偷从兵器库出发，玩家带宝从侧门撤离',
    replayLost:'实战回放 · 小偷从竖井出发，在回音井抓住玩家',
    mapPreview:'地图预览', liveGame:'实时对局', importedReplay:'导入回放',
    oldTrace:'地图预览 · 检测到旧版轨迹。请用新版游戏输入 start. 开始新局。',
    liveTrace:'实时轨迹 · trace.ndjson · 每秒刷新', livePaused:'已暂停 · 保留最后读取的数据',
    needsServer:'实时模式需要本地 HTTP 服务。直接打开文件也可以导入轨迹或观看胜负回放。',
    imported:name => `导入轨迹 · ${name}`,
    importError:message => `导入失败 · ${message} · 保留上一局面`,
    liveError:message => `等待实时轨迹 · ${message} · 保留上一局面`,
    missingTrace:code => `找不到 trace.ndjson（HTTP ${code}）`,
    badJson:line => `第 ${line} 行不是有效的 JSON`,
    badMap:'缺少有效的地图记录', badRoom:'房间编号或地图坐标无效',
    badPassage:'地图通道无效或引用了未知房间', noSnapshots:'还没有行动快照',
    badSnapshot:number => `第 ${number} 个状态快照的字段无效`,
    badPlayers:number => `第 ${number} 个快照的队员位置无效`,
    readError:'无法读取轨迹'
  },
  en: {
    title:'Relic Heist', subtitle:'Reach the treasure first, evade the thief, and escape the ruins.',
    language:'Language', importTrace:'Import trace', watch:'Watch live game', stopWatching:'Pause live view',
    map:'Ruins map', chooseReplay:'Choose replay', currentGame:'Current game', winReplay:'Win replay', lossReplay:'Loss replay',
    start:'Start', player:'Player', thief:'Thief', end:'End', treasure:'Treasure', oneWay:'→ One-way', planned:'Thief’s planned route',
    focusRoutes:'Focus on current routes', allRoutes:'Show all passages', mapHint:'Scroll sideways to explore the map',
    timeline:'Action timeline', prev:'Previous step', next:'Next step', play:'Play', pause:'Pause',
    state:'Game state', changes:'What changed', remainingPlan:'Thief’s remaining plan',
    topology:(rooms,both,one) => `${rooms} rooms · ${both} two-way · ${one} one-way`,
    playerNumber:id => `Player ${id}`, carrier:id => `Held by player ${id}`, playerHas:'Held by a player', thiefHas:'Held by thief',
    opening:'New game', playerAction:'Player action', thiefAction:'Thief action', replan:'Replan', finished:'Game over',
    victory:'Treasure secured', defeat:'Escape failed', chase:'The thief gives chase', playerPickup:'Player takes the treasure', thiefPickup:'Thief takes the treasure',
    thiefReplan:'Thief replans', step:n => `Turn ${n}`,
    escapedWithTreasure:room => `The player escaped through ${room} with the treasure.`,
    sealed:'The exits sealed before the treasure could be carried out.', thiefEscaped:'The thief escaped with the treasure.',
    caught:room => `The thief caught the treasure carrier in ${room}.`,
    pickedUp:(who,room) => `${who} took the treasure in ${room}.`,
    moveDetail:(id,from,to) => `Player ${id} · ${from} → ${to}`,
    handedOver:(from,to) => `Player ${from} handed the treasure to player ${to}.`,
    playerPosition:'Player position', thiefPosition:'Thief position', ownership:'Treasure holder', inventory:'Player inventory',
    thiefGoal:'Thief’s goal', result:'Outcome', doorCountdown:'Exit countdown',
    empty:'Empty', none:'None', ended:'Ended', pending:'Inactive', rounds:n => `${n} ${n === 1 ? 'round' : 'rounds'}`,
    playing:'In progress', won:'Player victory', lost:'Player defeat',
    planChange:(before,after,same) => `Remaining plan · ${before} → ${after} steps${same ? ' (actions replaced)' : ''}`,
    unchanged:'Game state unchanged', initialState:'Initial state', chaseCancelled:'The player escaped. Pursuit cancelled.',
    matchEnded:'Game over.', awaitingAction:'Waiting for an action',
    replayWon:'Win replay · Thief starts in the Armoury. The player escapes through the Side Gate.',
    replayLost:'Loss replay · Thief starts in the Shaft and catches the player at the Echo Well.',
    mapPreview:'Map preview', liveGame:'Live game', importedReplay:'Imported replay',
    oldTrace:'Map preview · Older trace detected. Enter start. in the current game to begin a new round.',
    liveTrace:'Live trace · trace.ndjson · Updates every second', livePaused:'Paused · Showing the last available state',
    needsServer:'Live view requires a local HTTP server. You can still import a trace or play either built-in replay.',
    imported:name => `Imported trace · ${name}`,
    importError:message => `Import failed · ${message} · Showing the last available state`,
    liveError:message => `Waiting for live trace · ${message} · Showing the last available state`,
    missingTrace:code => `trace.ndjson not found (HTTP ${code})`,
    badJson:line => `Invalid JSON on line ${line}`,
    badMap:'Missing or invalid map record', badRoom:'Invalid room ID or coordinates',
    badPassage:'Invalid passage or unknown room', noSnapshots:'No game snapshots yet',
    badSnapshot:number => `Snapshot ${number} has invalid fields`,
    badPlayers:number => `Snapshot ${number} has invalid player positions`,
    readError:'Could not read the trace'
  }
};

const englishRooms = {
  main:'Main Gate', hall:'Hall', vault:'Vault', stairs:'Stairs', side:'Side Gate', tunnel:'Tunnel',
  store:'Storeroom', gallery:'Gallery', sanctum:'Sanctum', archive:'Archive', armory:'Armoury',
  cistern:'Cistern', crypt:'Crypt', well:'Echo Well', mechanism:'Mechanism Room', shaft:'Shaft'
};

const englishTraceReasons = {
  '已调用 Pyperplan 生成开局计划。':'Pyperplan generated the opening plan.',
  '宝藏被拿走了，小偷转身追人。':'The player took the treasure, so the thief switches to pursuit.',
  '小偷重新锁定了持宝人的位置。':'The thief replans for the carrier’s current position.',
  '旧计划无解、为空或下一步已经失效。':'The previous plan is empty, unsolved, or has an invalid next action.',
  '当前局面无解。':'No plan was found for the current state.'
};

function initialViewerLanguage() {
  const requested = new URLSearchParams(location.search).get('lang');
  if (Object.hasOwn(viewerMessages, requested)) return requested;
  try {
    return localStorage.getItem('relic-heist-language') === 'en' ? 'en' : 'zh';
  } catch {
    return 'zh';
  }
}

let viewerLanguage = initialViewerLanguage();

function tr(key, ...values) {
  const message = viewerMessages[viewerLanguage][key];
  return typeof message === 'function' ? message(...values) : message;
}
