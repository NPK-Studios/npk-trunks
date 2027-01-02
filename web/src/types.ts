export interface KeyGroup {
  keys: string[]
  label: string
}

interface AppEvent<Action extends string, Payload> {
  event: 'sendAppEvent'
  app: 'os'
  action: Action
  payload: Payload
}

export type NuiMessage =
  | AppEvent<'setKeysVisible', boolean>
  | AppEvent<'setKeys', KeyGroup[]>
