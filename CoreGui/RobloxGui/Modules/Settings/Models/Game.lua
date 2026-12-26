local Game = {}

function Game.new()
	return {}
end

function Game.fromGameCache(data)
	local Game2 = Game.new()
	Game2.universeId = data.UniverseId
	Game2.placeId = data.PlaceId
	Game2.name = data.Name
	Game2.playerCount = data.PlayerCount
	Game2.imageToken = data.ImageToken
	Game2.totalUpVotes = data.VoteData.UpVotes
	Game2.totalDownVotes = data.VoteData.DownVotes
	return Game2
end

function Game.fromJsonData(data)
	local Game2 = Game.new()
	Game2.universeId = data.universeId
	Game2.placeId = data.placeId
	Game2.name = data.name
	Game2.playerCount = data.playerCount
	Game2.imageToken = data.imageToken
	Game2.totalUpVotes = data.totalUpVotes
	Game2.totalDownVotes = data.totalDownVotes
	return Game2
end

return Game