local CorePackages = game:GetService("CorePackages")
local Players = game:GetService("Players")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local Cryo = require(CorePackages.Packages.Cryo)
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

local LoggingProtocol = require(CorePackages.Workspace.Packages.LoggingProtocol)
local default = LoggingProtocol.default
local EventStreamReporter = require(CorePackages.Workspace.Packages.TelemetryService).EventStreamReporter
local UnifiedEventLogEnums = require(CorePackages.Workspace.Packages.AvatarExperienceAnalytics).UnifiedEventLogEnums

local unifiedLoggingSurface = require(CorePackages.Workspace.Packages.AvatarExperienceNavigation).Enums.UnifiedLoggingSurface

local UnifiedEventLogConstants = require(CorePackages.Workspace.Packages.AvatarExperienceAnalytics).UnifiedEventLogConstants
local itemTypeEnum = require(CorePackages.Workspace.Packages.AvatarExperienceModel).Enums.ItemTypeEnum

local TIMED_OPTION_BY_DAYS = require(CorePackages.Workspace.Packages.AvatarExperienceAnalytics).Constants.TIMED_OPTION_BY_DAYS
local AXUnifiedEventFilter = require(CorePackages.Workspace.Packages.AvatarExperienceAnalytics).AXUnifiedEventFilter

local UnifiedEventCounterAggregator = require(CorePackages.Workspace.Packages.AvatarExperienceAnalytics).UnifiedEventCounterAggregator

local FFlagAXUnifiedEventCounters = require(CorePackages.Workspace.Packages.AvatarExperienceFlags).FFlagAXUnifiedEventCounters

local FFlagAXUnifiedEventStrictPayloads = require(CorePackages.Workspace.Packages.AvatarExperienceFlags).FFlagAXUnifiedEventStrictPayloads

local FFlagAXUnifiedEventJourneySession = require(CorePackages.Workspace.Packages.AvatarExperienceFlags).FFlagAXUnifiedEventJourneySession
local journeySession = require(CorePackages.Workspace.Packages.AvatarExperienceAnalytics).Lib.JourneySession

local getMarketplaceUnifiedItemType = require(CorePackages.Workspace.Packages.AvatarExperienceAnalytics).Utils.getMarketplaceUnifiedItemType

local getMarketplaceUnifiedAssetType = require(CorePackages.Workspace.Packages.AvatarExperienceAnalytics).Utils.getMarketplaceUnifiedAssetType

local getMarketplaceUnifiedBundleType = require(CorePackages.Workspace.Packages.AvatarExperienceAnalytics).Utils.getMarketplaceUnifiedBundleType

local _ = {
	SEND_EVENT_DEFERRED = 0,
	SEND_EVENT_IMMEDIATELY = 1,
	SEND_ROBLOX_TELEMETRY_EVENT = 2,
}

local Analytics = {}

Analytics.__index = Analytics
function Analytics.__tostring(): string
	return "Service(Analytics)"
end

function Analytics.new(inspecteeUid, ctx, version: number?)
	local self = {}

	setmetatable(self, Analytics)

	self.eventStream = EventStreamReporter.new(default)

	self.pid = tostring(game.PlaceId)
	self.uid = tostring(Players.LocalPlayer.UserId)
	self.feature = "inspectAndBuy"
	self.inspecteeUid = inspecteeUid
	self.ctx = ctx
	self.version = version
	function self.reportOpenInspectMenu()
		local v = {}

		self:report("inspectUser", v)
	end

	function self.reportTryOnButtonClicked(itemType, itemID)
		local v = {
			itemType = itemType,
			itemID = itemID,
		}

		self:report("tryItem", v)
	end

	function self.reportFavoriteItem(itemType, itemID, favorite, success, failureReason, favoriteCount)
		local v = {
			itemType = itemType,
			itemID = itemID,
			favorite = favorite,
			success = success,
			failureReason = failureReason,
			favoriteCount = favoriteCount,
		}

		self:report("favoriteItem", v)
	end

	function self.reportPurchaseAttempt(itemType, itemID)
		local v = {
			itemType = itemType,
			itemID = itemID,
		}

		self:report("purchaseAttemptItem", v)
	end

	function self.reportPurchaseAttemptUnifiedEvent(itemType, itemID, data)
		self:reportUnifiedEvent({
			action = UnifiedEventLogEnums.MarketplaceUnifiedAction.PURCHASE_ATTEMPT,
			itemId = if FFlagAXUnifiedEventStrictPayloads and itemID ~= nil then tostring(itemID) else itemID,
			itemType = if FFlagAXUnifiedEventStrictPayloads then getMarketplaceUnifiedItemType(itemType) else itemType,
			organicTimedOption = if data.timedOptionDays ~= nil then TIMED_OPTION_BY_DAYS[data.timedOptionDays] else nil,

			assetType = if itemType == itemTypeEnum.Asset
				then (if FFlagAXUnifiedEventStrictPayloads then getMarketplaceUnifiedAssetType(data.itemSubType) else data.itemSubType)
				else nil,

			bundleType = if itemType == itemTypeEnum.Bundle
				then (if FFlagAXUnifiedEventStrictPayloads then getMarketplaceUnifiedBundleType(data.itemSubType) else data.itemSubType)
				else nil,

			organicItemPrice = data.price or 0,
		})

		local v = {
			itemType = itemType,
			itemID = itemID,
		}
		self:report("purchaseAttemptItem", v)
	end

	function self.reportPurchaseSuccessUnifiedEvent(itemType, itemID, data)
		self:reportUnifiedEvent({
			action = UnifiedEventLogEnums.MarketplaceUnifiedAction.PURCHASE_SUCCESS,
			itemId = if FFlagAXUnifiedEventStrictPayloads and itemID ~= nil then tostring(itemID) else itemID,
			itemType = if FFlagAXUnifiedEventStrictPayloads then getMarketplaceUnifiedItemType(itemType) else itemType,
			organicTimedOption = if data.timedOptionDays ~= nil then TIMED_OPTION_BY_DAYS[data.timedOptionDays] else nil,

			assetType = if itemType == itemTypeEnum.Asset
				then (if FFlagAXUnifiedEventStrictPayloads then getMarketplaceUnifiedAssetType(data.itemSubType) else data.itemSubType)
				else nil,

			bundleType = if itemType == itemTypeEnum.Bundle
				then (if FFlagAXUnifiedEventStrictPayloads then getMarketplaceUnifiedBundleType(data.itemSubType) else data.itemSubType)
				else nil,

			organicItemPrice = data.price or 0,
		})

		local v = {
			itemType = itemType,
			itemID = itemID,
		}
		self:report("purchaseSuccessItem", v)
	end

	function self.reportPurchaseSuccess(itemType, itemID)
		local v = {
			itemType = itemType,
			itemID = itemID,
		}

		self:report("purchaseSuccessItem", v)
	end

	function self.reportItemDetailPageOpened(itemType, itemID)
		local v = {
			itemType = itemType,
			itemID = itemID,
		}

		self:report("itemDetailView", v)
	end

	local function getPlatformString()
		local platform = UserInputService:GetPlatform()
		local platformString = "Unknown"

		if platform == Enum.Platform.Windows then
			platformString = "Windows"
		elseif platform == Enum.Platform.OSX then
			platformString = "OSX"
		elseif platform == Enum.Platform.IOS then
			platformString = "IOS"
		elseif platform == Enum.Platform.Android then
			local userAgent = HttpService:GetUserAgent()
			platformString = string.find(userAgent, "AmazonAppStore") and "Amazon" or "Android"

			if string.find(userAgent, "OculusQuest3Store") then
				platformString = "Quest"
			end
		elseif platform == Enum.Platform.XBoxOne or platform == Enum.Platform.XBox360 then
			platformString = "XBox"
		elseif platform == Enum.Platform.UWP then
			platformString = "UWP"
		elseif platform == Enum.Platform.PS4 or platform == Enum.Platform.PS3 or platform == Enum.Platform.PS5 then
			platformString = "PlayStation"
		end

		return platformString
	end

	self.platformStr = getPlatformString()

	function self.sendCounter(p)
		if RunService:IsStudio() then
			return
		end
		RbxAnalyticsService:ReportCounter("inspectAndBuy" .. "_" .. self.platformStr .. "_" .. p)
	end

	return self
end

function Analytics:report(p, p2)
	local v = {
		pid = self.pid,
		uid = self.uid,
		inspecteeUid = self.inspecteeUid,
		feature = "inspectAndBuy",
		event_sender_api = 2,
		inspectAndBuyVersion = self.version,
	}

	local joined = Cryo.Dictionary.join(v, p2)
	self.eventStream:sendTelemetryEvent(self.ctx, p, joined)
end

function Analytics:reportUnifiedEvent(p)
	local v = { surface = unifiedLoggingSurface.IN_EXPERIENCE_INSPECT_BUY }

	local joined = Cryo.Dictionary.join(
		v,
		p,
		if FFlagAXUnifiedEventJourneySession then { journeySessionId = journeySession.get() } else {}
	)

	if FFlagAXUnifiedEventCounters then
		UnifiedEventCounterAggregator.record(joined, AXUnifiedEventFilter.filter(joined, { skipReporting = true }))
	end
	self.eventStream:sendTelemetryEvent(self.ctx, UnifiedEventLogConstants.EVENT_NAME, joined)
end

return Analytics