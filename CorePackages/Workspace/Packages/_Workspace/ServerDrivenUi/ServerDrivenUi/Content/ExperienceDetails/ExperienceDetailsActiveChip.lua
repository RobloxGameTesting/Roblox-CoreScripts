local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent
local Players = game:GetService("Players")

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local SignalsReact = require(parent.SignalsReact)

local DataHydration = require(parent.DataHydration)
local GameTile = require(parent.GameTile)
local Localization = require(parent.Localization)
local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)

local SduiChip = require(parent.SduiFoundation).SduiChip
local usePlayerCountText = GameTile.usePlayerCountText
local useLocalization = Localization.Hooks.useLocalization
local gameDetailsSubpage = DiscoveryAnalytics.Events.gameDetailsSubpage
local useNavigateToServers = require(ServerDrivenUi.Content.ExperienceDetails.Hooks.useNavigateToServers)

local function ExperienceDetailsActiveCountChip(props)
	local layoutOrder = props.layoutOrder
	local universeId = props.universeId

	local signalState = SignalsReact.useSignalState(DataHydration.Game.getGameInfoStore(false).getAndFetchGameInfo(universeId).data)

	local numActivePlayers = usePlayerCountText(signalState and signalState.playerCount or 0)

	local localization = useLocalization({
		numActivePlayers = { "Feature.GameDetails.Label.LowercaseNumberPlaying", numActivePlayers = numActivePlayers },
	})

	local navigateToServers = useNavigateToServers(universeId)

	local onActivated = React.useCallback(function()
		local rootPlaceId = signalState and signalState.rootPlaceId
		if rootPlaceId then
			gameDetailsSubpage({
				uid = tostring(Players.LocalPlayer and Players.LocalPlayer.UserId),
				universeId = universeId,
				placeId = tostring(rootPlaceId),
				subpage = "Servers",
				action = "open",
				ctx = "ExperienceDetailsActiveCountChip",
			}, "ExperienceDetailsActiveCountChip")
		end

		navigateToServers()
	end, { universeId, signalState, navigateToServers })

	return React.createElement(SduiChip, {
		text = localization.numActivePlayers,
		layoutOrder = layoutOrder,
		leadingIconName = Foundation.Enums.IconName.TwoPeople,
		onActivated = onActivated,
	})
end

return React.memo(ExperienceDetailsActiveCountChip)