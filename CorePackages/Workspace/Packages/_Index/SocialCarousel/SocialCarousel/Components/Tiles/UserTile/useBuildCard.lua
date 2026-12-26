local SocialCarousel = script:FindFirstAncestor("SocialCarousel")
local parent = SocialCarousel.Parent

local canViewBuild = require(parent.BuildExperiencePlaytestLaunch.canViewBuild)
local DataHydration = require(parent.DataHydration)
local Foundation = require(parent.Foundation)
local GameJoinCard = require(parent.GameJoinCard)
local React = require(parent.React)
local Responsive = require(parent.Responsive)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useNavigation = require(parent.Navigation).useNavigation
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy
local AppPage = require(parent.RobloxAppEnums).AppPage
local FFlagMobileGameJoinCardGamepadSupport = require(parent.SharedFlags).FFlagMobileGameJoinCardGamepadSupport

local useSocialCarouselContext = require(SocialCarousel.Contexts.useSocialCarouselContext)

local isPresenceInBuild = DataHydration.Presence.isPresenceInBuild

local function useBuildCard(data)
	local navigation = useNavigation()
	local socialCarouselContext = useSocialCarouselContext()
	local openBuildCardUserId = socialCarouselContext.openBuildCardUserId
	local setOpenBuildCardUserId = socialCarouselContext.setOpenBuildCardUserId
	local setOpenGameJoinCardUserId = socialCarouselContext.setOpenGameJoinCardUserId
	local hasOpenGameJoinCardUserId = socialCarouselContext.openGameJoinCardUserId ~= nil
	local userId = data.userId
	local presenceInBuild = useAppPolicy(canViewBuild) and isPresenceInBuild(data.presence)
	local localization = useLocalization({ build = "CommonUI.Features.NavBar.Build" })
	local isTouch = data.preferredInput == Responsive.Input.Touch
		or FFlagMobileGameJoinCardGamepadSupport and data.isPhoneOrTablet
	local canOpen = isTouch or data.preferredInput ~= Responsive.Input.Directional

	local onClose = React.useCallback(function()
		setOpenBuildCardUserId(function(p: string?)
			return if p ~= userId then p else nil
		end)
	end, { userId, setOpenBuildCardUserId })
	local v = openBuildCardUserId == userId and (not presenceInBuild or hasOpenGameJoinCardUserId)
	React.useEffect(function()
		if v then
			onClose()
		end
	end, { v, onClose })

	local isOpen = presenceInBuild and openBuildCardUserId == userId and not hasOpenGameJoinCardUserId
	local onActivated = React.useCallback(
		function()
			if isTouch then
				navigation.navigate(AppPage.BuildJoinCard, { userId = userId })
			else
				setOpenBuildCardUserId(if isOpen then nil else userId)
				if setOpenGameJoinCardUserId then
					setOpenGameJoinCardUserId(nil)
				end
			end
		end,
		{
			navigation,
			userId,
			isTouch,
			isOpen,
			setOpenBuildCardUserId,
			setOpenGameJoinCardUserId,
		}
	)

	return React.useMemo(
		function()
			return {
				isInBuild = presenceInBuild,
				canOpen = canOpen,
				onActivated = onActivated,
				contextualInfo = if presenceInBuild
					then { text = localization.build, icon = Foundation.Enums.IconName.Nebula }
					else nil,

				popover = if presenceInBuild
					then React.createElement(GameJoinCard.BuildJoinCardPopover, {
						userId = userId,
						isOpen = isOpen,
						anchorRef = data.anchorRef,
						onClose = onClose,
						playerName = data.playerName,
					})
					else nil,
			}
		end,
		{
			presenceInBuild,
			canOpen,
			onActivated,
			localization.build,
			userId,
			isOpen,
			data.anchorRef,
			onClose,
			data.playerName,
		}
	)
end

return useBuildCard