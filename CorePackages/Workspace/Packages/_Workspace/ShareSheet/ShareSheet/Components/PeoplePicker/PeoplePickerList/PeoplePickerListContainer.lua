local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local PeoplePickerEmptyState = require(script.Parent.PeoplePickerEmptyState)
local PeoplePickerVirtualizedList = require(script.Parent.PeoplePickerVirtualizedList)
local usePeoplePickerListViewModel = require(script.Parent.usePeoplePickerListViewModel)
local usePeoplePickerPagination = require(ShareSheet.Components.PeoplePicker.usePeoplePickerPagination)

local View = Foundation.View

local function PeoplePickerListContainer(props)
	local peoplePickerListViewModel = usePeoplePickerListViewModel(props)

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,

		Size = UDim2.fromScale(1, 1),
		testId = "share-sheet-people-picker-list",
	}, {
		List = React.createElement(PeoplePickerVirtualizedList, {
			scrollResetQuery = props.scrollResetQuery,
			items = peoplePickerListViewModel.items,
			onConversationActivated = props.onConversationActivated,
			paginationProps = props.paginationProps,
			skeletonCount = peoplePickerListViewModel.skeletonCount,
		}),
		EmptyState = if peoplePickerListViewModel.shouldShowEmptyState
			then React.createElement(PeoplePickerEmptyState, {
				testId = "share-sheet-people-picker-empty-state",
			})
			else nil,
	})
end

return PeoplePickerListContainer