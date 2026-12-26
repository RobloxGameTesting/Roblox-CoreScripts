local CorePackages = game:GetService("CorePackages")
local Players = game:GetService("Players")

local React = require(CorePackages.Packages.React)
local SignalsReact = require(CorePackages.Packages.SignalsReact)

local Foundation = require(CorePackages.Packages.Foundation)
local useTokens = Foundation.Hooks.useTokens
local IconName = Foundation.Enums.IconName
local Visibility = Foundation.Enums.Visibility
local IconButton = Foundation.IconButton
local ScrollView = Foundation.ScrollView
local Text = Foundation.Text
local View = Foundation.View

local RobloxAppEnums = require(CorePackages.Workspace.Packages.RobloxAppEnums)
local RobloxAppHooks = require(CorePackages.Workspace.Packages.RobloxAppHooks)
local useDeviceOrientation = RobloxAppHooks.useDeviceOrientation

local Responsive = require(CorePackages.Workspace.Packages.Responsive)
local useBreakpointXOrLarger = Responsive.useBreakpointXOrLarger

local RoactUtils = require(CorePackages.Workspace.Packages.RoactUtils)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch

local PeopleService = require(CorePackages.Workspace.Packages.PeopleService)
local Enums = require(CorePackages.Workspace.Packages.ProfilePlatform.Enums)
local CurrentlyWearing = require(CorePackages.Workspace.Packages.ProfilePlatform.CurrentlyWearing)
local getProfilePlatform = require(CorePackages.Workspace.Packages.ProfilePlatform.getProfilePlatform)
local useDynamicSizeMargin = require(CorePackages.Workspace.Packages.ProfilePlatform.useDynamicSizeMargin)
local ProfileWrapperContext = require(CorePackages.Workspace.Packages.ProfilePlatform.ProfileWrapperContext)

local FFlagProfilePlatformGracefulVisibility = require(CorePackages.Workspace.Packages.ProfilePlatform.FFlagProfilePlatformGracefulVisibility)

local AddConnectionButton = require(script.Parent.AddConnectionButton)
local ProfileHeader = require(script.Parent.ProfileHeader)

local function fn(p)
	local tokens = useTokens()

	local profileWrapper = React.useContext(ProfileWrapperContext)
	local profileId = profileWrapper.profileId
	local profileType = profileWrapper.profileType

	local FriendStatusStore = React.useMemo(function()
		return PeopleService.getService("FriendStatusStore")
	end, {})

	local player = React.useMemo(function()
		return if p.userId then Players:GetPlayerByUserId(p.userId) else nil
	end, { p.userId })

	local signalState = SignalsReact.useSignalState(FriendStatusStore.getShouldShowFriendButton(p.userId, player))

	local deviceOrientation = useDeviceOrientation()
	local breakpointXOrLarger = useBreakpointXOrLarger(Responsive.Keys.Medium)
	local isPortrait = deviceOrientation == RobloxAppEnums.DeviceOrientationMode.Portrait
	local v = isPortrait and not breakpointXOrLarger

	local dynamicSizeMargin, onAbsoluteSizeChanged = useDynamicSizeMargin()

	local state, setState = React.useState(true)
	local state2, setState2 = React.useState(false)

	local dispatch = useDispatch()

	React.useEffect(function()
		local components = {
			{ component = Enums.Components.CurrentlyWearing },
			{ component = Enums.Components.UserProfileHeader },
		}
		if FFlagProfilePlatformGracefulVisibility then
			table.insert(components, { component = Enums.Components.Friends })
		end

		dispatch(getProfilePlatform.API({
			profileId = profileId,
			profileType = profileType,
			components = components,
			includeComponentOrdering = false,
			onlyEssentialComponents = if FFlagProfilePlatformGracefulVisibility then nil else true,
		}))
			:andThen(function(_)
				setState(false)
				setState2(false)
			end)
			:catch(function(_)
				setState(false)
				setState2(true)
			end)
	end, { profileId, profileType })

	if state then
		return nil
	end

	if state2 then
		return React.createElement(
			View,
			{ tag = "size-full col" },
			{
				BackBar = React.createElement(
					View,
					{ tag = "size-full-0 auto-y row padding-xsmall", LayoutOrder = 1 },
					{
						BackButton = React.createElement(IconButton, {
							icon = IconName.ChevronLargeLeft,
							onActivated = p.closePage,
						}),
					}
				),
				ErrorMessage = React.createElement(Text, {
					tag = "size-full-0 auto-y content-default text-title-medium",
					Text = "Error loading profile",
					LayoutOrder = 2,
				}),
			}
		)
	end

	return React.createElement(View, {
		tag = "size-full padding-bottom-medium",
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
	}, {
		BackBar = React.createElement(
			View,
			{ tag = "size-full-0 auto-y row padding-xsmall", LayoutOrder = 1 },
			{
				BackButton = React.createElement(IconButton, {
					icon = IconName.ChevronLargeLeft,
					onActivated = p.closePage,
				}),
			}
		),
		ScrollView = React.createElement(ScrollView, {
			tag = "size-full",
			scroll = {
				scrollBarVisibility = Visibility.Auto,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				CanvasSize = UDim2.fromScale(1, 0),
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
			},
			layout = {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, tokens.Padding.XXLarge),
			},
			padding = { top = UDim.new(0, 48) },
			LayoutOrder = 2,
		}, {
			ProfileHeaderContainer = React.createElement(View, {
				tag = {
					["size-full-0 auto-y"] = true,
					["col gap-xxlarge"] = v,
				},
				LayoutOrder = 1,
			}, {
				ProfileHeader = React.createElement(ProfileHeader, {
					profileId = profileId,
					layoutOrder = 1,
				}),
				AddConnectionButtonContainer = if signalState
					then React.createElement(View, {
						tag = {
							["size-full-0 auto-y"] = v,
							["size-2500-2200 row align-y-center"] = not v and not breakpointXOrLarger,
							["size-3000-2200 row align-y-center"] = not v and breakpointXOrLarger,
						},
						padding = if v
							then {
								left = UDim.new(0, dynamicSizeMargin),
								right = UDim.new(0, dynamicSizeMargin),
							}
							else nil,

						AnchorPoint = Vector2.new(1, 0),
						Position = UDim2.new(1, -dynamicSizeMargin, 0, 0),
						ZIndex = 2,
						LayoutOrder = 2,
					}, {
						AddConnectionButton = React.createElement(AddConnectionButton, {
							userId = p.userId,
						}),
					})
					else nil,
			}),

			CurrentlyWearingCarousel = React.createElement(CurrentlyWearing, { layoutOrder = 3 }),
		}),
	})
end

return React.memo(fn)