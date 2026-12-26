local GameTile = script:FindFirstAncestor("GameTile")
local parent = GameTile.Parent

local Loggers = require(parent.Loggers)
local LoggingProtocol = require(parent.LoggingProtocol)
local RobloxAppToastsRodux = require(parent.RobloxAppToastsRodux)
local SharedFlags = require(parent.SharedFlags)
local UserSignals = require(parent.UserSignals)

local default = LoggingProtocol.default
local PostSendUserSignal = UserSignals.PostSendUserSignal
local SetNetworkingErrorToast = RobloxAppToastsRodux.Thunks.SetNetworkingErrorToast
local UserSignalTypes = UserSignals.UserSignalTypes
local mutedError = Loggers.mutedError

local getGameTileHiddenStore = require(GameTile.HiddenGameTile.getGameTileHiddenStore)
local NotInterestedUserSignalTelemetryEventConfigs = require(GameTile.NotInterestedUserSignalTelemetryEventConfigs)

local FFlagLuaAppNotInterestedTileFeedbackButton = SharedFlags.FFlagLuaAppNotInterestedTileFeedbackButton

local function undoGameNotInterested(data): boolean
	if not data.appPage then
		default:logRobloxTelemetryCounter(
			NotInterestedUserSignalTelemetryEventConfigs.NotInterestedMissingAppPage,
			1
		)
		data.dispatch(SetNetworkingErrorToast())
		return false
	end

	data.setGameHidden(data.universeId, false)

	local feedbackOpener
	if FFlagLuaAppNotInterestedTileFeedbackButton then
		local gameTileHiddenStore = getGameTileHiddenStore(data.collectionId or "")
		feedbackOpener = gameTileHiddenStore.getFeedbackOpeners(false)[data.universeId]
		gameTileHiddenStore.setGameFeedbackOpener(data.universeId, nil)
	end
	if data.onOptimisticUnhide then
		data.onOptimisticUnhide()
	end

	local success, result = pcall(function()
		PostSendUserSignal(
			data.networking,
			{ boolValue = false },
			{
				id = data.universeId,
				assetType =
					if data.isSponsored then UserSignalTypes.AssetType.SponsoredGame else UserSignalTypes.AssetType.Game,
				signalOrigin = {
					productSurface = data.appPage,
					topicId = data.collectionId or "",
					subIds = { data.collectionId or "" },
				},
			},
			UserSignalTypes.SignalValueType.Bool,
			UserSignalTypes.SignalType.NotInterested
		):catch(
			function(networkingErrorToast)
				data.setGameHidden(data.universeId, true)
				if FFlagLuaAppNotInterestedTileFeedbackButton and feedbackOpener then
					local gameTileHiddenStore = getGameTileHiddenStore(data.collectionId or "")
					if gameTileHiddenStore.getFeedbackOpeners(false)[data.universeId] == nil then
						gameTileHiddenStore.setGameFeedbackOpener(data.universeId, feedbackOpener)
					end
				end
				data.dispatch(SetNetworkingErrorToast(networkingErrorToast))
				default:logRobloxTelemetryCounter(
					NotInterestedUserSignalTelemetryEventConfigs.NotInterestedUserSignalFailed,
					1
				)
			end
		)
	end)

	if not success then
		data.setGameHidden(data.universeId, true)
		if FFlagLuaAppNotInterestedTileFeedbackButton and feedbackOpener then
			getGameTileHiddenStore(data.collectionId or "").setGameFeedbackOpener(data.universeId, feedbackOpener)
		end
		mutedError(result)
	end

	return true
end

return undoGameNotInterested