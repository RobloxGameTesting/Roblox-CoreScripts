local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local UIBlox = require(parent.UIBlox)
local useStyle = UIBlox.Core.Style.useStyle
local useTextSizeOffset = UIBlox.Core.Style.useTextSizeOffset

local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local useDebouncedUserSearch = require(script.Parent.Utils.useDebouncedUserSearch)
local UserCellWithCheckbox = require(script.Parent.UserCellWithCheckbox)
local PaginatedChatMembers = require(script.Parent.PaginatedChatMembers)
local SelectedMembersBar = require(script.Parent.SelectedMembersBar)
local FFlagDebugAppChatEnableDomLocators = require(AppChat.Flags.FFlagDebugAppChatEnableDomLocators)
local DomLocators = require(AppChat.Utils.DomLocators)

local function renderUserEntry(item: string, flag: boolean, p, style, _)
	local key = if flag then "search_" .. item else item

	return React.createElement(Foundation.View, {
		tag = "size-full-0 auto-y",
		key = key,
	}, {
		cellContent = React.createElement(UserCellWithCheckbox, {
			style = style,
			userId = item,
		}),
		debugId = p.isDebugEnabled and React.createElement(Foundation.Text, {
			tag = "auto-xy position-bottom-right anchor-bottom-right",
			Text = item,
		}) or nil,
	})
end

local function SelectChatMembers(props)
	local localization = useLocalization({ suggested = "Feature.Friends.Label.Suggested" })
	local style = useStyle()
	local textSizeOffset = useTextSizeOffset()
	local debouncedUserSearch, onChanged, text = useDebouncedUserSearch(props.conversation)
	local ref = React.useRef(nil)
	local onActivated = React.useCallback(function()
		onChanged("")

		if ref and ref.current then
			ref.current.focus()
		end
	end, { onChanged })
	local flag = text ~= ""

	local renderItem = React.useCallback(
		function(p)
			local item = p.item
			return renderUserEntry(item, flag, { isDebugEnabled = props.isDebugEnabled }, style, textSizeOffset)
		end,
		{
			props.isDebugEnabled,
			flag,
			style,
			textSizeOffset,
		}
	)

	local shouldShowSelectChatMembersBar = props.shouldShowSelectChatMembersBar
	return React.createElement(
		Foundation.View,
		{ tag = "size-full col gap-small bg-surface-0" },
		{
			TopSection = React.createElement(
				Foundation.View,
				{ tag = "col size-full-0 auto-y gap-small padding-x-medium", LayoutOrder = 1 },
				{
					selectedMembersBar = shouldShowSelectChatMembersBar and React.createElement(SelectedMembersBar, {
						LayoutOrder = 1,
					}) or nil,

					searchBar = React.createElement(Foundation.TextInput, {
						tag = "size-full-0 auto-y",
						LayoutOrder = 2,
						label = "",
						text = text,
						width = UDim.new(1, 0),
						placeholder = props.searchFriendsText,
						leadingIcon = "icons/actions/friend_sort/search_people",
						onChanged = onChanged,
						iconTrailing = if flag
							then {
								name = Foundation.Enums.IconName.CircleX,
								onActivated = onActivated,
							}
							else nil,

						textBoxRef = ref,
						testId = if FFlagDebugAppChatEnableDomLocators
							then DomLocators.selectChatMembersSearchInput(text)
							else nil,
					}),
				}
			),

			friendsList = React.createElement(
				Foundation.View,
				{ LayoutOrder = 3, tag = "size-full-0 fill" },
				{
					paginatedFriendsList = React.createElement(PaginatedChatMembers, {
						userIds = if flag then debouncedUserSearch else props.friendIds,
						renderItem = renderItem,
						fetchMoreFriends = if flag then nil else props.fetchMoreFriends,
						headerText = if flag then nil else localization.suggested,
					}),
				}
			),
		}
	)
end

return React.memo(SelectChatMembers)