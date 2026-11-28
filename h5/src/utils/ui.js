export function warnLevelTagClass(lvl) {
  if (lvl === '红色') return 'tag-red'
  if (lvl === '橙色') return 'tag-orange'
  if (lvl === '黄色') return 'tag-yellow'
  return 'tag-blue'
}

export function warnLevelBorderColor(lvl) {
  if (lvl === '红色') return 'var(--red-warn)'
  if (lvl === '橙色') return 'var(--orange-warn)'
  if (lvl === '黄色') return 'var(--yellow-warn)'
  return 'var(--blue-warn)'
}

export function statusTagClass(status) {
  if (status === '正常' || status === '正常蓄水' || status === '在线') return 'tag-normal'
  if (status === '接近警戒' || status === '接近汛限') return 'tag-yellow'
  if (status === '离线维护') return 'tag-gray'
  return 'tag-red'
}
