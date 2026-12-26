local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local React = require(parent.React)

local PeoplePickerHeaderContainer = require(script.Parent.PeoplePickerHeader.PeoplePickerHeaderContainer)
local PeoplePickerListContainer = require(script.Parent.PeoplePickerList.PeoplePickerListContainer)
local usePeoplePickerPagination = require(script.Parent.usePeoplePickerPagination)
local usePeoplePickerSearch = require(script.Parent.usePeoplePickerSearch)
local Recipient = require(ShareSheet.Recipients.Recipient)
local Types = require(ShareSheet.Types)

local function usePeoplePickerViewModel(data)
	local search = data.search
	local peoplePickerPagination = usePeoplePickerPagination({
		conversationCount = #data.recipients,
		isEligibilityLoading = data.isEligibilityLoading,
		isPeoplePickerDisplayed = data.isPeoplePickerDisplayed,
		loadMore = data.loadMore,
		listResult = data.listResult,
	})

	local goBack = React.useCallback(function()
		search.reset()
		data.onBack()
	end, { data.onBack, search.reset })

	return {
		viewModel = {
			headerProps = {
				goBack = goBack,
				query = search.query,
				setQuery = search.setQuery,
			},
			listProps = {
				recipients = data.recipients,
				filterQuery = data.filterQuery,
				scrollResetQuery = search.debouncedQuery,
				isLoading = peoplePickerPagination.isLoading,
				onConversationActivated = data.onConversationActivated,
				paginationProps = peoplePickerPagination.paginationProps,
				selectedConversationIds = data.selectedConversationIds,
				LayoutOrder = 1,
			},
		},
	}
end

return usePeoplePickerViewModel