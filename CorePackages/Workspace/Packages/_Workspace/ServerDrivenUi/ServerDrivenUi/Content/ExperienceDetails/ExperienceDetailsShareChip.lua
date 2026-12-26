local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local SignalsReact = require(parent.SignalsReact)

local DataHydration = require(parent.DataHydration)
local Game = DataHydration.Game
local Localization = require(parent.Localization)

local SduiChip = require(parent.SduiFoundation).SduiChip
local useLocalization = Localization.Hooks.useLocalization
local useExperienceDetailsShare = require(ServerDrivenUi.Content.ExperienceDetails.Hooks.useExperienceDetailsShare)

local function ExperienceDetailsShareChip(props)
	local layoutOrder = props.layoutOrder
	local universeId = props.universeId

	local localization = useLocalization({ share = "Feature.SocialShare.Action.Share" })

	local signalState = SignalsReact.useSignalState(Game.getGameInfoStore(false).getAndFetchGameInfo(universeId).data)
	local onActivated = useExperienceDetailsShare(
		universeId,
		signalState and signalState.rootPlaceId or nil,
		"ExperienceDetailsShareChip"
	)

	return React.createElement(SduiChip, {
		text = localization.share,
		leadingIconName = Foundation.Enums.IconName.ArrowThickToRight,
		onActivated = onActivated,
		layoutOrder = layoutOrder,
	})
end

return React.memo(ExperienceDetailsShareChip)