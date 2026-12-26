local AdService = game:GetService("AdService")
local TeleportService = game:GetService("TeleportService")
local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local HttpRbxApiService = game:GetService("HttpRbxApiService")
local Promise = require(CorePackages.Packages.Promise)
local Roact = require(CorePackages.Packages.Roact)

local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local httpRequest = require(RobloxGui.Modules.Common.httpRequest)
local result = httpRequest(HttpRbxApiService)

local teleportHistoryButtons = game:GetEngineFeature("TeleportHistoryButtons")

local FFlagMoveTraversalButtonToSideSheet = require(CorePackages.Workspace.Packages.SharedFlags).FFlagMoveTraversalButtonToSideSheet

local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)
local GetGameNameAndDescription = require(CorePackages.Workspace.Packages.GameDetailRodux).GetGameNameAndDescription
local flag = false

local v = 0
local adTeleportInfo, v2 = AdService:GetAdTeleportInfo()
if adTeleportInfo > 0 and (v2 == 0 or v2 == game.GameId) then
	v = adTeleportInfo
	if teleportHistoryButtons then
		flag = true
	end
end

if teleportHistoryButtons and v == 0 then
	local thirdPartyTeleportInfo = TeleportService:GetThirdPartyTeleportInfo(false)
	if thirdPartyTeleportInfo > 0 then
		v = thirdPartyTeleportInfo
	end
	flag = false
end

local function truncateWithEllipsis(name, p: number) -- 1 equivalent call inferred from this helper
	if p < #name then
		return string.sub(name, 1, p - 3) .. "..."
	end
	return name
end

local placeName
local promise = Promise.defer(function(callback)
	if v > 0 then
		GetGameNameAndDescription(result, v):andThen(function(p)
			placeName = p.Name
			if teleportHistoryButtons then
				placeName = truncateWithEllipsis(p.Name, 30) -- inferred equivalent call
			end
		end):await()
	end

	callback()
end)

local BackButtonController = {}

function BackButtonController.getTooltipText()
	if placeName == nil then
		return RobloxTranslator:FormatByKey("InGame.CommonUI.Label.ReturnFallback")
	end
	return RobloxTranslator:FormatByKey("InGame.CommonUI.Label.ReturnTo", { placeName = placeName })
end

function BackButtonController.getTooltipTextTimeout()
	if placeName == nil then
		Promise.any({ promise, Promise.delay(1) }):await()
	end
	return BackButtonController.getTooltipText()
end

if FFlagMoveTraversalButtonToSideSheet then
	function BackButtonController.onTooltipTextReady(callback)
		promise:andThen(callback)
	end
end

function BackButtonController.getMenuText()
	local binding, fn = Roact.createBinding(BackButtonController.getTooltipText())
	if placeName == nil then
		pcall(function()
			promise:andThen(function()
				fn(BackButtonController.getTooltipText())
			end)
		end)
	end
	return binding
end

function BackButtonController.initiateBackButtonTeleport(p)
	if teleportHistoryButtons then
		if flag then
			AdService:ReturnToPublisherExperience(p)
		else
			TeleportService:TeleportTrustedBackForth(false)
		end
	end
	AdService:ReturnToPublisherExperience(p)
end

function BackButtonController.hasReturnUniverse(): boolean
	return v > 0
end

return BackButtonController