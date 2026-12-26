local GameJoinCard = script:FindFirstAncestor("GameJoinCard")
local parent = GameJoinCard.Parent

local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local DesktopGameJoinCard = require(GameJoinCard.Components.DesktopGameJoinCard.DesktopGameJoinCard)
local BuildJoinCardMedia = require(script.Parent.BuildJoinCardMedia)
local useBuildJoinCardViewModel = require(script.Parent.useBuildJoinCardViewModel)

local function noop(_) end

local function BuildJoinCardPopoverContainer(props)
	local buildJoinCardViewModel = useBuildJoinCardViewModel({
		userId = props.userId,
		onClose = props.onClose,
		keepsOpenOnNavigation = false,
	})
	local localization = useLocalization({
		isMakingGameIn = "Feature.Profile.Label.IsMakingGameIn",
		build = "CommonUI.Features.NavBar.Build",
	})
	local content = {
		media = React.createElement(BuildJoinCardMedia, {
			userId = props.userId,
			slot = "Icon",
		}),
		activityText = localization.isMakingGameIn,
	}
	return React.createElement(DesktopGameJoinCard, {
		layoutOrder = 1,
		playerName = props.playerName,
		experienceName = localization.build,
		gameIconUrl = "",
		isLoading = false,
		onJoin = noop,
		onViewExperienceDetails = noop,
		anchorRef = props.anchorRef,
		isOpen = props.isOpen,
		onClose = props.onClose,
		isConsole = false,
		consolePlatformLabel = "",
		actions = buildJoinCardViewModel.actions,
		content = content,
	})
end

return BuildJoinCardPopoverContainer