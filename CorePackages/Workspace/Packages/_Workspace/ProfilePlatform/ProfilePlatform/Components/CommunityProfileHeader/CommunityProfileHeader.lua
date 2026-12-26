local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local UIBlox = require(parent.UIBlox)
local HorizontalPageMargin = UIBlox.App.Container.HorizontalPageMargin
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local abbreviateCount = require(parent.Localization).abbreviateCount
local useLocalization = require(parent.Localization).Hooks.useLocalization

local RoactUtils = require(parent.RoactUtils)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local navigateDown = require(parent.NavigationRodux).Thunks.NavigateDown
local AppPage = require(parent.RobloxAppEnums).AppPage
local Enums = require(ProfilePlatform.Common.Enums)

local Image = Foundation.Image
local Text = Foundation.Text
local View = Foundation.View

local SocialCountsItem = require(ProfilePlatform.Components.UserProfileHeader.SocialCountsItem)
local TextKeys = require(ProfilePlatform.Common.TextKeys)

local FFlagEnablePressingCommunityOwnerInPeekView = require(ProfilePlatform.Flags.FFlagEnablePressingCommunityOwnerInPeekView)
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local function CommunityProfileHeader(props)
	local dispatch = useDispatch()

	local localization = useLocalization({
		byOwner = { TextKeys.ByOwner, ownerName = props.ownerName },
		members = TextKeys.Members,
		followers = TextKeys.Followers,
		follower = TextKeys.Follower,
	})

	local text = React.useMemo(function()
		if props.hasSocialModules then
			return localization.members
		end
		if props.membersCount == 1 then
			return localization.follower
		end
		return localization.followers
	end, { localization, props.membersCount, props.hasSocialModules })

	local fn = if FFlagEnablePressingCommunityOwnerInPeekView
		then function()
			if props.ownerUserId then
				local v = {
					name = AppPage.ProfilePlatform,
					detail = props.ownerUserId,
					extraProps = { profileType = Enums.ProfileTypes.User },
				}
				if FFlagSignalsNavP3Dispatch then
					navigationCommands.down(navigationCommands.fromLegacyPage(v))
				else
					dispatch(navigateDown(v))
				end
			end
		end
		else nil

	return React.createElement(HorizontalPageMargin, {
		layoutOrder = props.layoutOrder,
		backgroundTransparency = 1,
		size = UDim2.new(1, 0, 0, 0),
		useAutomaticSizing = true,
	}, {
		Container = React.createElement(
			View,
			{ LayoutOrder = 1, tag = "col size-full-0 auto-xy gap-xsmall" },
			{
				HeaderInformation = React.createElement(
					View,
					{ LayoutOrder = 1, tag = "row gap-medium size-full-0 auto-xy" },
					{
						CommunityThumbnail = React.createElement(Image, {
							LayoutOrder = 1,
							tag = "radius-medium self-center",
							Image = props.thumbnail,
							Size = UDim2.new(0, 80, 0, 80),
						}),
						Names = React.createElement(View, {
							LayoutOrder = 2,
							tag = "fill col size-full-0 auto-y align-y-center gap-small",
							Size = UDim2.new(1, 0, 0, 80),
						}, {
							CommunityName = if props.name
								then React.createElement(Text, {
									LayoutOrder = 1,
									tag = "content-emphasis auto-xy text-heading-small text-wrap text-align-x-left",
									Text = props.name,
								})
								else nil,

							OwnerName = if props.ownerName
								then React.createElement(Text, {
									LayoutOrder = 2,
									tag = "content-default auto-xy text-body-medium text-wrap text-align-x-left",
									Text = localization.byOwner,
									onActivated = if FFlagEnablePressingCommunityOwnerInPeekView then fn else nil,
								})
								else nil,
						}),
					}
				),

				Counts = React.createElement(
					View,
					{ LayoutOrder = 2, tag = "size-full-0 auto-xy" },
					{
						MembersCount = React.createElement(SocialCountsItem, {
							layoutOrder = 1,
							text = text,
							count = abbreviateCount(props.membersCount),
							onActivated = function() end,
						}),
					}
				),
			}
		),
	})
end

return CommunityProfileHeader