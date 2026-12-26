local PeopleReactView = script:FindFirstAncestor("PeopleReactView")
local parent = PeopleReactView.Parent
local FFlagPeopleTabUseProfileFrameThumbnail = require(PeopleReactView.Flags.FFlagPeopleTabUseProfileFrameThumbnail)

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local PeopleService = require(parent.PeopleService)
local SignalsReact = require(parent.SignalsReact)
local UserProfiles = require(parent.UserProfiles)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local RobloxAppEnums = require(parent.RobloxAppEnums)

local Avatar = Foundation.Avatar
local Icon = Foundation.Icon
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local InputSize = Foundation.Enums.InputSize
local Text = Foundation.Text
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens
local useSignalBinding = SignalsReact.useSignalBinding
local useDeviceOrientation = RobloxAppHooks.useDeviceOrientation
local useIsRobloxSubscriber = UserProfiles.Hooks.useIsRobloxSubscriber

local useInExperienceCombinedName = require(PeopleReactView.Hooks.useInExperienceCombinedName)

local PlatformName = require(PeopleReactView.Components.Buttons.PlatformName)
local PersonButtonRow = require(PeopleReactView.Components.List.PersonButtonRow)
local PeoplePageLayoutContext = require(PeopleReactView.PeoplePageLayoutContext)

local formatUsername = UserProfiles.Formatters.formatUsername

local SharedFlags = require(parent.SharedFlags)
local FFlagEnableBlackbirdCheck = SharedFlags.FFlagEnableBlackbirdCheck
local FFlagPeopleListButtonOverflow = require(PeopleReactView.Flags.FFlagPeopleListButtonOverflow)
local defineFastFlag = game:DefineFastFlag("PlayerListRefactorUsernameFormatting", false)
local getFFlagAddPeoplePageCardLayout = PeopleService.getService("Flags").GetFFlagAddPeoplePageCardLayout

local function PersonRow(props)
	local tokens = useTokens()
	local deviceOrientation = useDeviceOrientation()
	local isPortrait = deviceOrientation == RobloxAppEnums.DeviceOrientationMode.Portrait
	local peoplePageLayout = React.useContext(PeoplePageLayoutContext)
	local v = isPortrait or FFlagPeopleListButtonOverflow and peoplePageLayout.isCompact
	local isRobloxSubscriber
	if FFlagEnableBlackbirdCheck then
		isRobloxSubscriber = useIsRobloxSubscriber(tostring(props.person.UserId))
	end

	local ref = React.useRef(nil)

	local ref2 = React.useCallback(function(current)
		local FocusNavigationService = PeopleService.getService("FocusNavigationService")
		FocusNavigationService.registerFrame(current, props.person.UserId)
		ref.current = current
	end, { props.person.UserId })

	local text

	if getFFlagAddPeoplePageCardLayout() then
		text = useInExperienceCombinedName(props.person.UserId, props.person.DisplayName)
	else
		local PeopleListStore = React.useMemo(function()
			return PeopleService.getService("PeopleListStore")
		end, {})

		local profile = React.useMemo(function()
			return PeopleListStore.getProfile(props.person.UserId)
		end, { props.person.UserId })

		local signalBinding = useSignalBinding(profile)

		text = signalBinding:map(function(text)
			return if text and string.len(text) > 0 then text else props.person.DisplayName
		end)
	end

	local backgroundStyle = {
		Color3 = tokens.Color.Shift.Shift_300.Color3,
		Transparency = tokens.Color.Shift.Shift_300.Transparency,
	}

	local element = React.createElement(Avatar, {
		userId = props.person.UserId,
		size = InputSize.Large,
		backgroundStyle = backgroundStyle,
		includeProfileFrame = FFlagPeopleTabUseProfileFrameThumbnail,
		LayoutOrder = 1,
	})

	local name = React.createElement(Text, {
		Text = text,
		textStyle = { Color3 = tokens.Color.Content.Default.Color3 },
		tag = "text-label-medium auto-xy text-align-x-left text-truncate-end",
		LayoutOrder = 1,
	})

	return React.createElement(View, {
		tag = {
			["padding-small row bg-surface-200 radius-medium"] = true,
			["size-full-2600 gap-medium"] = v,
			["size-full-1500"] = not v,
		},
		LayoutOrder = props.layoutOrder,
		ref = ref2,
	}, {
		PortraitAvatar = v and element or nil,
		RowContent = React.createElement(View, {
			tag = {
				["gap-medium size-full align-y-center text-no-wrap"] = true,
				["flex-between row"] = not v,
				col = v,
			},
			LayoutOrder = 2,
		}, {
			LeftContent = React.createElement(View, {
				tag = {
					["row gap-medium align-y-center text-no-wrap"] = true,
					["size-full-0 auto-y"] = v,
					["size-0-full auto-x"] = not v,
				},
				LayoutOrder = 1,
			}, {
				Avatar = not v and element or nil,
				NameContainer = React.createElement(
					View,
					{ tag = "col gap-small auto-xy flex-evenly", LayoutOrder = 2 },
					{
						DisplayName = if FFlagEnableBlackbirdCheck and isRobloxSubscriber
							then React.createElement(
								View,
								{ tag = "row gap-xsmall auto-xy align-y-center", LayoutOrder = 1 },
								{
									Name = name,
									SubscriptionBadge = React.createElement(Icon, {
										name = IconName.RobloxPlus,
										size = IconSize.Small,
										style = { Color3 = tokens.Color.Content.Default.Color3 },
										LayoutOrder = 2,
									}),
								}
							)
							else name,

						UserName = React.createElement(Text, {
							Text =
								if defineFastFlag then formatUsername(props.person.Name) else "@" .. props.person.Name,
							tag = "text-caption-small auto-xy text-align-x-left content-muted text-truncate-end",
							LayoutOrder = 2,
						}),
					}
				),
			}),
			RightContent = React.createElement(
				View,
				{ tag = "row auto-x size-0-1000 gap-medium", LayoutOrder = 2 },
				{
					PersonButtonRow = React.createElement(PersonButtonRow, {
						userId = props.person.UserId,
						index = props.layoutOrder,
						personRowRef = ref,
					}),
					PlatformNameSection = React.createElement(PlatformName, {
						UserId = props.person.UserId,
					}),
				}
			),
		}),
	})
end

return PersonRow