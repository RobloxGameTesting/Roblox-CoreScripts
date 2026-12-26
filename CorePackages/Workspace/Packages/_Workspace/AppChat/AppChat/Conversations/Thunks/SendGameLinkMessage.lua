local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local FFlagLuaAppDefaultHttpRetry = require(parent.SharedFlags).FFlagLuaAppDefaultHttpRetry
local Http = require(parent.Http)
local HttpRequest = require(parent.HttpRequest)
local Promise = require(parent.Promise)
local LuauPolyfill = require(parent.LuauPolyfill)

local SendTextMessage = require(script.Parent.SendTextMessage)
local result = require(AppChat.Logger):new(script.Name)

local Url = Http.Url

local config = HttpRequest.config({
	requestFunction = function(p: string, p2: string, p3)
		return HttpRequest.requestFunctions.HttpRbxApi(p, p2, p3)
	end,
	maxRetryCount =
		if FFlagLuaAppDefaultHttpRetry then game:DefineFastInt("SendGameLinkMessageHttpRetryCount", 4) else nil,
})

local function fetchRootPlaceId(p: number) -- 1 equivalent call inferred from this helper
	local text = `{Url.GAME_URL}v1/games?universeIds={p}`
	return config(text, "GET"):andThen(function(p)
		local data = p and p.responseBody and p.responseBody.data
		local v = data and data[1]
		return v and v.rootPlaceId or nil
	end)
end

return function(p: string, p2: number)
	return function(object)
		return fetchRootPlaceId(p2):andThen(function(p3: number?) -- inferred equivalent call
			if not p3 then
				return Promise.reject(`no root place id for universe {p2}`)
			end

			local text = `{Url.BASE_URL}games/{p3}`
			return object:dispatch(SendTextMessage(p, text, nil))
		end)
			:catch(function(err)
				result:warning(`SendGameLinkMessage failed for universe {p2}: {tostring(err)}`)
				return Promise.reject(err)
			end)
	end
end