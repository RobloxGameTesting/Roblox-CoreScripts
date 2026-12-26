local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local SignalsReact = require(parent.SignalsReact)

local DataHydration = require(parent.DataHydration)
local Game = DataHydration.Game
local RoactUtils = require(parent.RoactUtils)
local UniversalAppPolicy = require(parent.UniversalAppPolicy)
local SharedFlags = require(parent.SharedFlags)
local CentralOverlay = require(parent.CentralOverlay)
local Localization = require(parent.Localization)

local SduiChip = require(parent.SduiFoundation).SduiChip
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useAppPolicy = UniversalAppPolicy.useAppPolicy
local CloseCentralOverlay = CentralOverlay.Thunks.CloseCentralOverlay
local useLocalization = Localization.Hooks.useLocalization
local AbuseVector = require(parent.GenericAbuseReporting.AbuseVector)
local OpenDynamicAbuseReport = require(parent.GenericAbuseReporting.OpenDynamicAbuseReport)

local FFlagAddThumbnailSelectorReport = SharedFlags.FFlagAddThumbnailSelectorReport

local function ExperienceDetailsReportChip(props)
	local layoutOrder = props.layoutOrder
	local universeId = props.universeId
	local dispatch = useDispatch()

	local appPolicy = useAppPolicy(function(p)
		return p.getGameReportingDisabled()
	end)

	local localization = useLocalization({ report = "Feature.GameDetails.Action.Report" })

	local signalState = SignalsReact.useSignalState(Game.getGameInfoStore(false).getAndFetchGameInfo(universeId).data)
	local rootPlaceId = signalState and signalState.rootPlaceId

	local onActivated = React.useCallback(
		function()
			if not rootPlaceId then
				return
			end
			dispatch(OpenDynamicAbuseReport({
				abuseVector = AbuseVector.Place,
				targetId = rootPlaceId,
				custom = if FFlagAddThumbnailSelectorReport then { universeId = universeId } else nil,

				onClose = function()
					dispatch(CloseCentralOverlay())
				end,
			}))
		end,
		{
			universeId,
			rootPlaceId,
			dispatch,
		}
	)

	if appPolicy then
		return nil
	end

	return React.createElement(SduiChip, {
		text = localization.report,
		leadingIconName = Foundation.Enums.IconName.Flag,
		onActivated = onActivated,
		layoutOrder = layoutOrder,
	})
end

return React.memo(ExperienceDetailsReportChip)