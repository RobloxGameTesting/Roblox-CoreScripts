local PeopleReactView = script:FindFirstAncestor("PeopleReactView")
local parent = PeopleReactView.Parent

local React = require(parent.React)

local RobloxAppEnums = require(parent.RobloxAppEnums)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local useDeviceOrientation = RobloxAppHooks.useDeviceOrientation

local Foundation = require(parent.Foundation)
local View = Foundation.View
local useScaledValue = Foundation.Hooks.useScaledValue
local useTokens = Foundation.Hooks.useTokens

local Constants = require(PeopleReactView.Constants)
local FFlagPeopleListButtonOverflow = require(PeopleReactView.Flags.FFlagPeopleListButtonOverflow)
local useCardWidth = require(PeopleReactView.Hooks.useCardWidth)
local usePeopleWindowWidth = require(PeopleReactView.Hooks.usePeopleWindowWidth)
local getPersonCardHeight = require(PeopleReactView.Utils.getPersonCardHeight)
local getPersonRowPlaceholderTag = require(PeopleReactView.Utils.getPersonRowPlaceholderTag)
local isPeoplePageCompact = require(PeopleReactView.Utils.isPeoplePageCompact)
local resolveMinimumCardWidth = require(PeopleReactView.Utils.resolveMinimumCardWidth)

local count = Constants.PEOPLEPAGE.PEOPLE_CARDS.MAX_CARD_COLUMNS
	* Constants.PEOPLEPAGE.PEOPLE_CARDS.PLACEHOLDER_CARD_ROW_COUNT
local PLACEHOLDER_ROW_COUNT = Constants.PEOPLEPAGE.PERSON_ROW.PLACEHOLDER_ROW_COUNT

local function PeoplePagePlaceholder(props)
	local tokens = useTokens()
	local medium = tokens.Gap.Medium

	local deviceOrientation = useDeviceOrientation()
	local isPortrait = deviceOrientation == RobloxAppEnums.DeviceOrientationMode.Portrait
	local peopleWindowWidth, v = usePeopleWindowWidth()

	local v2 = isPortrait or FFlagPeopleListButtonOverflow and isPeoplePageCompact(peopleWindowWidth)

	local scaledValue = useScaledValue(Constants.PEOPLEPAGE.PEOPLE_CARDS.MINIMUM_CARD_WIDTH)
	local minimumCardWidth = resolveMinimumCardWidth(props.minimumCardWidth, scaledValue, tokens.Config.UI.Scale)

	local cardWidth, fn = useCardWidth()
	local size = React.useMemo(function()
		return cardWidth:map(function(xOffset: number)
			return UDim2.fromOffset(xOffset, getPersonCardHeight(xOffset, tokens))
		end)
	end, { cardWidth, tokens })

	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		fn(minimumCardWidth, guiObject.AbsoluteSize.X, medium)
	end, { fn, minimumCardWidth, medium })

	local isCard = props.peoplePageLayout ~= nil and props.peoplePageLayout == Enum.PeoplePageLayout.Card
	local hasPeoplePageLayout = props.peoplePageLayout ~= nil

	local children = {}
	for i = 1, 2 do
		children["CoreButton" .. i] = React.createElement(View, {
			tag = "flex-x-fill grow size-0-1200 radius-medium bg-surface-200",
			LayoutOrder = i,
			testId = "peoplePagePlaceholderCoreButton",
		})
	end

	local children2 = {
		Title = React.createElement(View, {
			tag = "radius-small bg-surface-100",
			Size = UDim2.fromOffset(tokens.Size.Size_1400 * 2, tokens.Size.Size_350),
			LayoutOrder = 1,
		}),
	}
	if hasPeoplePageLayout then
		children2.LayoutToggle = React.createElement(
			View,
			{
				tag = "row gap-xxsmall auto-xy padding-xsmall radius-medium bg-shift-100",
				LayoutOrder = 2,
				testId = "peoplePagePlaceholderLayoutToggle",
			},
			{
				Card = React.createElement(View, {
					tag = "size-1000-1000 radius-medium",
					LayoutOrder = 1,
					testId = "peoplePagePlaceholderLayoutToggleCard",
				}),
				List = React.createElement(View, {
					tag = "size-1000-1000 radius-medium",
					LayoutOrder = 2,
					testId = "peoplePagePlaceholderLayoutToggleList",
				}),
			}
		)
	end

	local people

	if isCard then
		local children3 = {}
		for i = 1, count do
			children3["Card" .. i] = React.createElement(View, {
				tag = "radius-medium bg-surface-100",
				Size = size,
				LayoutOrder = i,
				testId = "peoplePagePlaceholderCard",
			})
		end
		people = React.createElement(View, {
			tag = "size-full-0 auto-y",
			layout = {
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, medium),
				Wraps = true,
			},
			LayoutOrder = 2,
			onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		}, children3)
	else
		local children3 = {}
		local personRowPlaceholderTag = getPersonRowPlaceholderTag(v2)
		for i = 1, PLACEHOLDER_ROW_COUNT do
			children3["Row" .. i] = React.createElement(View, {
				tag = personRowPlaceholderTag,
				LayoutOrder = i,
				testId = "peoplePagePlaceholderRow",
			})
		end
		people = React.createElement(
			View,
			{ tag = "col gap-small size-full-0 auto-y", LayoutOrder = 2 },
			children3
		)
	end

	return React.createElement(View, {
		tag = {
			["col size-full-0 auto-y padding-bottom-small"] = true,
			["padding-x-medium"] = not isPortrait,
		},
		testId = "peoplePagePlaceholder",
		ref = if FFlagPeopleListButtonOverflow then v else nil,
	}, {
		Header = React.createElement(
			View,
			{ tag = "col gap-large size-full-0 auto-y padding-bottom-large", LayoutOrder = 1 },
			{
				CoreButtons = React.createElement(
					View,
					{ tag = "row gap-large size-full-0 auto-y", LayoutOrder = 1 },
					children
				),
				TitleRow = React.createElement(
					View,
					{ tag = "row flex-x-between align-y-center size-full-0 auto-y", LayoutOrder = 2 },
					children2
				),
			}
		),
		People = people,
	})
end

return React.memo(PeoplePagePlaceholder)