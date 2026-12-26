local GameJoinCard = script:FindFirstAncestor("GameJoinCard")
local parent = GameJoinCard.Parent

local React = require(parent.React)
local Navigation = require(parent.Navigation)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local MobileGameJoinCard = require(GameJoinCard.Components.MobileGameJoinCard.MobileGameJoinCard)
local BuildJoinCardMedia = require(script.Parent.BuildJoinCardMedia)
local useBuildJoinCardViewModel = require(script.Parent.useBuildJoinCardViewModel)
local usePlayerName = require(GameJoinCard.Hooks.usePlayerName)

local function noop(_) end

local function BuildJoinCardSheetContainer()
	local navigation = Navigation.useNavigation()
	local param = navigation.getParam("userId")
	assert(type(param) == "string" and param ~= "", "BuildJoinCard route needs a userId param")
	local playerName = usePlayerName(param)
	local isNavigationFocused = Navigation.useNavigationFocus()
	local onClose = React.useCallback(function()
		navigation.goBack()
	end, { navigation })

	local buildJoinCardViewModel = useBuildJoinCardViewModel({
		userId = param,
		onClose = onClose,
		keepsOpenOnNavigation = true,
	})

	local localization = useLocalization({ subtitle = "Feature.Profile.Label.IsMakingGameInBuild" })
	local content = {
		media = React.createElement(BuildJoinCardMedia, {
			userId = param,
			slot = "Banner",
		}),
		title = playerName,
		subtitle = localization.subtitle,
	}
	return React.createElement(MobileGameJoinCard, {
		isNavigationFocused = isNavigationFocused,
		onClose = onClose,
		onJoin = noop,
		onViewExperienceDetails = noop,
		onChat = noop,
		canUsePlatformChat = false,
		userId = param,
		universeId = "",
		playerName = playerName,
		experienceName = "",
		isLoading = false,
		isInExperience = false,
		actions = buildJoinCardViewModel.actions,
		content = content,
	})
end

return BuildJoinCardSheetContainer