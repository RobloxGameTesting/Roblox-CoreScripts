local HttpService = game:GetService("HttpService")

local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Http = require(parent.Http)
local Promise = require(parent.Promise)

local createHttpPort = require(AppChat.AppChatData.Ports.createHttpPort)

local function decodeBody(p) -- 1 equivalent call inferred from this helper
	local postBody = if p ~= nil then p.postBody else nil
	if type(postBody) ~= "string" then
		return postBody
	end
	local success, result = pcall(function()
		return HttpService:JSONDecode(postBody)
	end)
	return if success then result else postBody
end

local function createFakeServer()
	local dict = {}
	local list = {}

	local function request(endpoint, url: string, method: string, p)
		local v = {
			endpoint = endpoint,
			url = url,
			method = method,
			body = decodeBody(p), -- inferred equivalent call
		}
		table.insert(list, v)

		local fn = dict[endpoint]
		if fn == nil then
			return Promise.reject(`AppChatData.Testing: no response scripted for {endpoint}`)
		end
		local v2 = if type(fn) == "function" then fn(v) else fn
		local status = v2.status or 200
		local state = {
			responseBody = v2.body,
			responseCode = status,
			StatusCode = status,
		}
		if status >= 200 and status < 300 then
			return Promise.resolve(state)
		end

		if v2.body ~= nil then
			state.Body = HttpService:JSONEncode(v2.body)
		end
		return Promise.reject(state)
	end

	return {
		request = request,
		respond = function(key, p)
			dict[key] = p
		end,
		getCalls = function(endpoint)
			if endpoint == nil then
				return table.clone(list)
			end
			local result = {}
			for _, item in list do
				if item.endpoint == endpoint then
					table.insert(result, item)
				end
			end
			return result
		end,
	}
end

return createFakeServer