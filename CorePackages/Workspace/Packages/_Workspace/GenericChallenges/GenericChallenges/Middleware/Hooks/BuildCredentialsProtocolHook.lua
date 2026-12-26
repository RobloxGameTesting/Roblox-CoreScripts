local GenericChallenges = script:FindFirstAncestor("GenericChallenges")
local HttpService = game:GetService("HttpService")

local parent = GenericChallenges.Parent
local default = require(parent.CredentialsProtocol).CredentialsProtocol.default
local JavascriptHybrid = require(GenericChallenges.Types.JavascriptHybrid)
local BuildHybridCallback = require(GenericChallenges.Middleware.BuildHybridCallback)

local getFFlagLuaAppEnableCredentialsProtocol = require(parent.CredentialsProtocol).Flags.GetFFlagLuaAppEnableCredentialsProtocol

local getFIntLuaAppCredentialsProtocolAvailableTimeout = require(parent.CredentialsProtocol).Flags.GetFIntLuaAppCredentialsProtocolAvailableTimeout

local getFIntLuaAppCredentialsProtocolTimeout = require(parent.CredentialsProtocol).Flags.GetFIntLuaAppCredentialsProtocolTimeout

local defineFastFlag = game:DefineFastFlag("EnableGetCredentialsInCredentialsProtocolHook", false)
local ExecuteJavaScriptInWebView = require(GenericChallenges.Utils.ExecuteJavaScriptInWebView)

local function BuildCredentialsProtocolHook(data)
	local currentDefault = default
	local v = ExecuteJavaScriptInWebView
	local fFlagLuaAppEnableCredentialsProtocol = getFFlagLuaAppEnableCredentialsProtocol()
	if data ~= nil and data.defaultExecuteJavaScriptInWebView ~= nil then
		v = data.defaultExecuteJavaScriptInWebView
	end
	if data ~= nil and data.defaultCredentialsProtocol ~= nil then
		currentDefault = data.defaultCredentialsProtocol
	end
	if data ~= nil and data.defaultCredentialsProtocolEnabled ~= nil then
		fFlagLuaAppEnableCredentialsProtocol = data.defaultCredentialsProtocolEnabled
	end
	return function(p): boolean
		if fFlagLuaAppEnableCredentialsProtocol then
			if p.feature == JavascriptHybrid.Feature.CredentialsProtocolAvailable then
				currentDefault:isAvailable(
					default.CredentialsTypes.FIDO2,
					getFIntLuaAppCredentialsProtocolAvailableTimeout()
				)
					:andThen(function(p2)
						local isAvailable = p2.isAvailable or false
						v.Execute(p.data.callId, tostring(isAvailable))
					end)
					:catch(function()
						v.Execute(p.data.callId, "false")
					end)
			elseif defineFastFlag and p.feature == JavascriptHybrid.Feature.GetCredentials then
				currentDefault:getCredentials(
					default.CredentialsTypes.FIDO2,
					p.data.authenticationOptionsJSON,
					getFIntLuaAppCredentialsProtocolTimeout()
				)
					:andThen(function(value)
						v.Execute(
							p.data.callId,
							if value then HttpService:JSONEncode(value) else ""
						)
					end)
					:catch(function()
						v.Execute(p.data.callId, "")
					end)
			end
		end

		return false
	end
end

return BuildCredentialsProtocolHook