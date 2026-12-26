local PeopleReactView = script:FindFirstAncestor("PeopleReactView")
local parent = PeopleReactView.Parent

local React = require(parent.React)

local RobloxAppEnums = require(parent.RobloxAppEnums)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local useDeviceOrientation = RobloxAppHooks.useDeviceOrientation

local Foundation = require(parent.Foundation)
local View = Foundation.View

local FFlagPeopleListButtonOverflow = require(PeopleReactView.Flags.FFlagPeopleListButtonOverflow)

local GetScrollingFrameStore = require(PeopleReactView.Stores.GetScrollingFrameStore)

local PersonRow = require(PeopleReactView.Components.List.PersonRow)
local PeoplePageLayoutContext = require(PeopleReactView.PeoplePageLayoutContext)
local LazyScrollingComponent = require(PeopleReactView.Components.Common.LazyScrollingComponent)
local getPersonRowPlaceholderTag = require(PeopleReactView.Utils.getPersonRowPlaceholderTag)

local FFlagDeferPeoplePageContentsBesideSideSheet = require(parent.SharedFlags).FFlagDeferPeoplePageContentsBesideSideSheet

local memo = React.memo(function(p)
	return React.createElement(View, {
		tag = if FFlagDeferPeoplePageContentsBesideSideSheet
			then getPersonRowPlaceholderTag(p.isPortrait)
			else {
				["bg-surface-200 radius-medium"] = true,
				["size-full-2600"] = p.isPortrait,
				["size-full-1500"] = not p.isPortrait,
			},
	})
end)

local function fn(props)
	local deviceOrientation = useDeviceOrientation()
	local isPortrait = deviceOrientation == RobloxAppEnums.DeviceOrientationMode.Portrait
	local peoplePageLayout = React.useContext(PeoplePageLayoutContext)
	local isPortrait2 = isPortrait or FFlagPeopleListButtonOverflow and peoplePageLayout.isCompact

	local personRow = React.createElement(PersonRow, {
		person = props.person,
		layoutOrder = props.layoutOrder,
	})

	local placeholder = React.createElement(memo, { isPortrait = isPortrait2 })

	if props.scrollingFrameStore then
		return React.createElement(LazyScrollingComponent, {
			scrollingFrameAbsolutePositionY = props.scrollingFrameStore.getAbsolutePositionY,
			scrollingFrameAbsoluteSizeY = props.scrollingFrameStore.getAbsoluteSizeY,
			scrollingFrameCanvasPositionY = props.scrollingFrameStore.getCanvasPositionY,
			placeholder = placeholder,
			placeholderLayoutOrder = props.layoutOrder,
		}, { PersonRow = personRow })
	end

	return personRow
end

return React.memo(fn)