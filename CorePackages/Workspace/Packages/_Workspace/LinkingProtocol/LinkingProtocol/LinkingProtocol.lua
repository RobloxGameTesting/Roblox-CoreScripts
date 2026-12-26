local parent = script.Parent
local parent2 = parent.Parent

local MessageBusService = game:GetService("MessageBusService")

local MessageBus = require(parent2.MessageBus)
local Promise = require(parent2.Promise)

local getFFlagEnableToSwitchToSettingsAppWithRouteLua = require(script.Parent.Flags.getFFlagEnableToSwitchToSettingsAppWithRouteLua)

local LinkingProtocolTypes = require(script.Parent.LinkingProtocolTypes)
local DeepLinkSource = require(script.Parent.Enums.DeepLinkSource)
local SettingsRoute = require(script.Parent.Enums.SettingsRoute)

local LinkingService = require(parent2.MockableProxyServices).LinkingService

local LinkingProtocol = ({})
LinkingProtocol.__index = LinkingProtocol
LinkingProtocol.DeepLinkSource = DeepLinkSource

local function getEngineFeature(p: string)
	return game:GetEngineFeature(p)
end

function LinkingProtocol.new(getEngineFeature2)
	return setmetatable({
		_getEngineFeature = getEngineFeature2 or getEngineFeature,
		isListeningForURLs = false,
		urlConnection = nil,
	}, LinkingProtocol)
end

function LinkingProtocol:registerURL(p: string, p2)
	local engineHandlingPolicy = if p2 then p2.engineHandlingPolicy else nil
	if engineHandlingPolicy and self._getEngineFeature("ExternalOriginOnlyUrlRegistration") then
		LinkingService:RegisterLuaUrlWithPolicy(p, engineHandlingPolicy)
	else
		LinkingService:RegisterLuaUrl(p)
	end
end

function LinkingProtocol:getUID()
	if not game:GetEngineFeature("EnableAppflyerUIDReporting") then
		return Promise.resolve("")
	end

	return Promise.new(function(resolve, _)
		MessageBusService:MakeRequest("Linking", "getUID", {}, function(p)
			resolve(p.uid)
		end, {})
	end)
end

function LinkingProtocol:detectURL(p: string)
	LinkingService:DetectUrl(p)
end

function LinkingProtocol:isInternalDlicEnabled()
	return self._getEngineFeature("EnableDLICInternalIngressSeeding")
end

function LinkingProtocol:createInternalDlic(p: string, p2)
	return LinkingService:CreateInternalDlic(p, p2)
end

function LinkingProtocol:detectDeeplinkIntent(p: string)
	LinkingService:DetectDlic(p)
end

function LinkingProtocol:adConsentResolved(p)
	MessageBusService:Publish("Linking.adConsentResolved", p)
end

function LinkingProtocol:getLastLuaURL()
	return LinkingService:GetLastLuaUrl()
end

function LinkingProtocol:listenForLuaURLs(callback, _: boolean?)
	self:stopListeningForLuaURLs()
	self.urlConnection = LinkingService.OnLuaUrl:Connect(function(p, _, p2)
		callback(p, p2)
	end)
	self.isListeningForURLs = true
	local result = LinkingService:StartLuaUrlDelivery()
	if result and result.url then
		callback(result.url, result.attributionUrl)
	end
end

function LinkingProtocol:stopListeningForLuaURLs()
	if self.isListeningForURLs then
		self.urlConnection:Disconnect()
		LinkingService:StopLuaUrlDelivery()
		self.isListeningForURLs = false
	end
end

function LinkingProtocol:openURL(p: string)
	return Promise.new(function(resolve, _)
		resolve(LinkingService:OpenUrl(p))
	end)
end

function LinkingProtocol:isURLRegistered(p: string)
	return Promise.new(function(resolve, _)
		resolve(LinkingService:IsUrlRegistered(p))
	end)
end

function LinkingProtocol:getAndClearLastPendingURL()
	if not game:GetEngineFeature("LinkingProtocolGetLastPendingUrlEnabled") then
		return Promise.resolve({ hasPendingUrl = false })
	end

	return Promise.new(function(resolve, _)
		resolve(LinkingService:GetAndClearLastPendingUrl())
	end)
end

function LinkingProtocol:switchToSettingsApp(p)
	local v = if getFFlagEnableToSwitchToSettingsAppWithRouteLua() then p else nil
	return Promise.new(function(resolve, _)
		resolve(LinkingService:SwitchToSettingsApp(v))
	end)
end

function LinkingProtocol:supportsSwitchToSettingsApp(_)
	return Promise.new(function(resolve, _)
		resolve(LinkingService:SupportsSwitchToSettingsApp())
	end)
end

LinkingProtocol.default = LinkingProtocol.new()

return LinkingProtocol