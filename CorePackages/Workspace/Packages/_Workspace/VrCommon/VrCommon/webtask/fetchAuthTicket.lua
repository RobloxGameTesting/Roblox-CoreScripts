local HttpService = game:GetService("HttpService")

local VrCommon = script:FindFirstAncestor("VrCommon")
local parent = VrCommon.Parent

local HttpClient = require(parent.HttpClient)
local LuauPolyfill = require(parent.LuauPolyfill)
local Url = require(parent.Http).Url

local function getClientAssertion(networkImpl)
	return HttpClient.asPromise(HttpClient.createRequest({
		networkImpl = networkImpl,
		method = "GET",
		url = `{Url.AUTH_URL}v1/client-assertion/`,
		analyticsKey = "auth.client-assertion",
		decode = HttpClient.decodeJson(function(p)
			return if typeof(p) == "table" then p.clientAssertion else nil
		end),
		headers = {},
	}))
end

local function decodeTicket(p)
	local _, v, v2 = HttpClient.decodeJson(function()
		return true
	end)(p)
	if v ~= nil then
		return nil, v, v2
	end
	local rbxauthenticationticket = if p.headers then p.headers["rbx-authentication-ticket"] else nil
	if typeof(rbxauthenticationticket) ~= "string" or rbxauthenticationticket == "" then
		return nil, "missing authentication ticket", p.statusCode
	end
	return rbxauthenticationticket, nil, nil
end

local function fetchAuthTicket(p)
	local networkImpl = p or HttpClient.createRequestInternalNetwork()
	return getClientAssertion(networkImpl)
		:catch(function()
			return nil
		end)
		:andThen(function(clientAssertion: string?)
			return HttpClient.asPromise(HttpClient.createRequest({
				networkImpl = networkImpl,
				method = "POST",
				url = `{Url.AUTH_URL}v1/authentication-ticket/`,

				body = if clientAssertion then HttpService:JSONEncode({ clientAssertion = clientAssertion }) else "{}",
				encode = HttpClient.encodeRaw("application/json"),
				analyticsKey = "auth.authentication-ticket",
				decode = decodeTicket,
				headers = {},
			}))
		end)
end

return fetchAuthTicket