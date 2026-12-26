local createSongInfoStore = require(script.createSongInfoStore)

return {
	createSongInfoStore = createSongInfoStore,
	getSongInfoStore = require(script.getSongInfoStore),
}