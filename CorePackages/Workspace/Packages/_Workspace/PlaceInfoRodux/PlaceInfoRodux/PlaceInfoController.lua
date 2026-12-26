local PlaceInfoRodux = script:FindFirstAncestor("PlaceInfoRodux")
local parent = PlaceInfoRodux.Parent

local Promise = require(parent.Promise)
local Http = require(parent.Http)
local HttpRequest = require(parent.HttpRequest)
local LuauPolyfill = require(parent.LuauPolyfill)

local Url = Http.Url

local PlaceInfoController = ({})
PlaceInfoController.__index = PlaceInfoController

function PlaceInfoController.new(requestImpl)
	local self = {}

	local config = HttpRequest.config({
		requestFunction = function(p: string, p2: string, p3)
			return HttpRequest.requestFunctions.HttpRbxApi(p, p2, p3)
		end,
	})

	self._placeInfo = {}
	self._requestImpl = requestImpl or config

	return setmetatable(self, PlaceInfoController)
end

function PlaceInfoController:name(p: number)
	return self:_getInfo(p, "name")
end

function PlaceInfoController:description(p: number)
	return self:_getInfo(p, "description")
end

function PlaceInfoController:universeId(p: number)
	return self:_getInfo(p, "universeId")
end

function PlaceInfoController:_fetchPlacesInfo(placeIds)
	local v = { placeIds = placeIds }

	local queryString = Url:makeQueryString(v)

	local text = string.format("%sv1/games/multiget-place-details?%s", Url.GAME_URL, queryString)

	return self._requestImpl(text, "GET")
end

function PlaceInfoController:getPlacesInfo(items)
	local promise = Promise.new(function(resolve, reject)
		self:_fetchPlacesInfo(items)
			:andThen(function(p)
				if not p or not p.responseBody then
					resolve(nil)
					return
				end
				local responseBody = p.responseBody
				local byPlaceId = {}
				for _, v in responseBody do
					local v2 = {
						universeId = v.universeId,
						name = v.name,
						description = v.description,
					}
					byPlaceId[v.placeId] = v2

					self._placeInfo[v.placeId] = v2
				end
				resolve(byPlaceId)
			end)
			:catch(function(err)
				reject(err)
			end)
	end)

	local placesInfo = {}
	for _, item in items do
		if self._placeInfo[item] then
			placesInfo[item] = Promise.resolve(self._placeInfo[item])
		else
			self._placeInfo[item] = promise:andThen(function(dict)
				return dict[item]
			end)
			placesInfo[item] = self._placeInfo[item]
		end
	end
	return placesInfo
end

function PlaceInfoController:_getInfo(key: number, key2: string)
	if self._placeInfo[key] and self._placeInfo[key][key2] then
		return Promise.resolve(self._placeInfo[key][key2])
	elseif self._placeInfo[key] then
		local entry = self._placeInfo[key]
		return entry:andThen(function(_)
			return self._placeInfo[key][key2]
		end)
	end

	return (self:getPlacesInfo({ key })[key]:andThen(function(dict)
		return dict[key2]
	end))
end

PlaceInfoController.default = PlaceInfoController.new()

return PlaceInfoController