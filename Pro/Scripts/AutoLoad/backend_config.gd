## Public client-side backend configuration.
##
## These values are endpoints and public identifiers used by the client.
## Never put PlayFab developer secrets, private keys, or server credentials here.
class_name BackendConfig
extends RefCounted

const GAME_SERVER_URL: String = "wss://api.gaiaproject.top"
const PLAYFAB_TITLE_ID: String = "1801CD"
const PLAYFAB_API_ENDPOINT: String = "https://1801CD.playfabapi.com"
const VERSION_CHECK_URL: String = "https://gaiaprojectupdate-1409733058.cos.ap-guangzhou.myqcloud.com/version.json"
