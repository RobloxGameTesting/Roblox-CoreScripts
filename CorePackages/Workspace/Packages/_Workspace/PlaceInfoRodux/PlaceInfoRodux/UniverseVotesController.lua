local PlaceInfoRodux = script:FindFirstAncestor("PlaceInfoRodux")
local parent = PlaceInfoRodux.Parent

local Promise = require(parent.Promise)
local Http = require(parent.Http)
local HttpRequest = require(parent.HttpRequest)
local LuauPolyfill = require(parent.LuauPolyfill)

local Url = Http.Url

local UniverseVotesController = ({})
UniverseVotesController.__index = UniverseVotesController

function UniverseVotesController.new(requestImpl)
	local self = {}

	local config = HttpRequest.config({
		requestFunction = function(p: string, p2: string, p3)
			return HttpRequest.requestFunctions.HttpRbxApi(p, p2, p3)
		end,
	})

	self._universeVotes = {}
	self._requestImpl = requestImpl or config

	return setmetatable(self, UniverseVotesController)
end

function UniverseVotesController:upVotes(p: number)
	return self:_getVotes(p, "upVotes")
end

function UniverseVotesController:downVotes(p: number)
	return self:_getVotes(p, "downVotes")
end

function UniverseVotesController:rating(p: number)
	return self:_getVotes(p, "rating")
end

function UniverseVotesController:_fetchUniversesVotes(universeIds)
	local v = { universeIds = universeIds }

	local queryString = Url:makeQueryString(v)

	local text = string.format("%sv1/games/votes?%s", Url.GAME_URL, queryString)

	return self._requestImpl(text, "GET")
end

function UniverseVotesController:getUniversesVotes(items)
	local promise = Promise.new(function(resolve, reject)
		self:_fetchUniversesVotes(items)
			:andThen(function(p)
				if not p or not p.responseBody then
					resolve(nil)
					return
				end
				local responseBody = p.responseBody
				local byId = {}
				for _, v in responseBody.data do
					local rating
					if v.upVotes + v.downVotes == 0 then
						rating = 0
					else
						rating = v.upVotes / (v.upVotes + v.downVotes)
					end

					local v2 = {
						universeId = v.id,
						upVotes = v.upVotes,
						downVotes = v.downVotes,
						rating = rating,
					}
					byId[v.id] = v2

					self._universeVotes[v.id] = v2
				end
				resolve(byId)
			end)
			:catch(function(err)
				reject(err)
			end)
	end)

	local universesVotes = {}
	for _, item in items do
		if self._universeVotes[item] then
			universesVotes[item] = Promise.resolve(self._universeVotes[item])
		else
			self._universeVotes[item] = promise:andThen(function(dict)
				return dict[item]
			end)

			universesVotes[item] = self._universeVotes[item]
		end
	end
	return universesVotes
end

function UniverseVotesController:_getVotes(key: number, key2: string)
	if self._universeVotes[key] and self._universeVotes[key][key2] then
		return Promise.resolve(self._universeVotes[key][key2])
	elseif self._universeVotes[key] then
		local universeVote = self._universeVotes[key]
		return universeVote:andThen(function(_)
			return self._universeVotes[key][key2]
		end)
	end

	return (self:getUniversesVotes({ key })[key]:andThen(function(dict)
		return dict[key2]
	end))
end

UniverseVotesController.default = UniverseVotesController.new()

return UniverseVotesController