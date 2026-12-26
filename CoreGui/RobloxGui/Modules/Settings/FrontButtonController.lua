local TeleportService = game:GetService("TeleportService")
local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local HttpRbxApiService = game:GetService("HttpRbxApiService")
local Promise = require(CorePackages.Packages.Promise)
local Roact = require(CorePackages.Packages.Roact)

local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local httpRequest = require(RobloxGui.Modules.Common.httpRequest)
local result = httpRequest(HttpRbxApiService)

local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)
local GetGameNameAndDescription = require(CorePackages.Workspace.Packages.GameDetailRodux).GetGameNameAndDescription
local teleportHistoryButtons = game:GetEngineFeature("TeleportHistoryButtons")

local v = 0
local thirdPartyTeleportInfo = 0

if teleportHistoryButtons then
	thirdPartyTeleportInfo = TeleportService:GetThirdPartyTeleportInfo(true)
end

if teleportHistoryButtons and thirdPartyTeleportInfo > 0 then
	v = thirdPartyTeleportInfo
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
			placeName = truncateWithEllipsis(p.Name, 30) -- inferred equivalent call
		end):await()
	end

	callback()
end)

local FrontButtonController = {}
function FrontButtonController.getTooltipText()
	if placeName == nil then
		return RobloxTranslator:FormatByKey("InGame.CommonUI.Label.ReturnFallback")
	end
	return RobloxTranslator:FormatByKey("InGame.CommonUI.Label.ReturnTo", { placeName = placeName })
end

function FrontButtonController.getTooltipTextTimeout()
	if placeName == nil then
		Promise.any({ promise, Promise.delay(1) }):await()
	end
	return FrontButtonController.getTooltipText()
end
function FrontButtonController.getMenuText()
	local binding, fn = Roact.createBinding(FrontButtonController.getTooltipText())
	if placeName == nil then
		pcall(function()
			promise:andThen(function()
				fn(FrontButtonController.getTooltipText())
			end)
		end)
	end
	return binding
end
function FrontButtonController.initiateFrontButtonTeleport()
	if teleportHistoryButtons then
		TeleportService:TeleportTrustedBackForth(true)
	end
end
function FrontButtonController.hasReturnUniverse(): boolean
	return v > 0
end
return FrontButtonController