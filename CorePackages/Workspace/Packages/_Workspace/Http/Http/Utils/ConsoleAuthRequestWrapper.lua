local MessageBusService = game:GetService("MessageBusService")

local Http = script:FindFirstAncestor("Http")
local parent = Http.Parent
local Promise = require(parent.Promise)
local Cryo = require(parent.Cryo)
local Logging = require(parent.AppCommonLib).Logging

local RequestTypes = require(Http.RequestTypes)
local FFlagEnableStrictConsoleAuthCredentialHeaders = require(Http.Flags.FFlagEnableStrictConsoleAuthCredentialHeaders)

return function(callback, url: string, method: string, p, flag: boolean?)
	return Promise.new(function(resolve, reject)
		local v = {}
		v.url = url
		v.method = method

		MessageBusService:MakeRequest("CredentialsProtocol", "getHeaders", v, function(p2)
			if not p2 or not p2.success then
				Logging.warn("credential headers error")

				reject({})
				if FFlagEnableStrictConsoleAuthCredentialHeaders and flag then
					return
				end
			end
			p.headers = Cryo.Dictionary.join(p.headers or {}, p2.headers or {})
			return callback(url, method, p):andThen(resolve):catch(reject)
		end, {})
	end)
end