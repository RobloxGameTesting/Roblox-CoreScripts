local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local ScrollView = Foundation.ScrollView
local View = Foundation.View
local Text = Foundation.Text
local ScrollBarVisibility = Foundation.Enums.ScrollBarVisibility

local TextKeys = require(Groups.Common.TextKeys)
local Types = require(Groups.Common.Types)
local GroupsListToolbar = require(script.Parent.GroupsListToolbar)
local GroupsListSection = require(script.Parent.GroupsListSection)
local GroupsListHeader = require(script.Parent.GroupsListHeader)
local GroupListItemSkeleton = require(script.Parent.GroupListItemSkeleton)

local v = table.freeze({})

local function renderSkeletons()
	local children = {}
	for i = 1, 3 do
		children[`Skeleton_{i}`] = React.createElement(GroupListItemSkeleton, { layoutOrder = i })
	end
	return children
end

local function GroupsList(props)
	local localization = useLocalization({
		primaryHeading = TextKeys.HeadingPrimary,
		myGroupsHeading = TextKeys.HeadingMyGroups,
		loadFailure = TextKeys.MessageLoadGroupListError,
		notInGroups = TextKeys.MessageNotInAnyGroups,
		noResults = TextKeys.MessageNoGroupsFound,
	})

	local groupsList = props.groupsList or v
	local state, onSearchTextChanged = React.useState("")
	local ref = React.useRef(nil)

	local group = React.useMemo(function()
		for _, group in ipairs(groupsList) do
			if group.isPrimary then
				return group
			end
		end
		return nil
	end, { groupsList })

	local groups = React.useMemo(function()
		if not group then
			return groupsList
		end

		local groups = {}
		for _, group2 in ipairs(groupsList) do
			if group2 ~= group then
				table.insert(groups, group2)
			end
		end
		return groups
	end, { groupsList, group })

	local groups2 = React.useMemo(function()
		if group then
			return { group }
		end
		return {}
	end, { group })

	React.useEffect(function()
		if state ~= "" and ref.current then
			ref.current.CanvasPosition = Vector2.new(0, 0)
		end
	end, { state })

	local flag = state ~= ""

	local idSet = React.useMemo(function()
		if not flag then
			return nil
		end
		local pattern = string.lower(state)
		local idSet = {}
		for _, group in ipairs(groupsList) do
			local name = string.lower(group.name or "")
			if string.find(name, pattern, 1, true) then
				idSet[group.id] = true
			end
		end
		return idSet
	end, { groupsList, state })

	local v2 = flag and idSet ~= nil and next(idSet) == nil

	local text = React.useMemo(function()
		if props.isLoading or not props.groupsList then
			return nil
		end

		if props.loadFailure then
			return localization.loadFailure
		end

		if #groupsList == 0 then
			return localization.notInGroups
		end

		if v2 then
			return localization.noResults
		end

		return nil
	end, { props.isLoading, props.groupsList, props.loadFailure, localization, groupsList, v2 })

	local v3 = props.isLoading and #groupsList == 0

	local flag2 = #groups2 > 0 or #groups > 0

	local listContent
	if v3 then
		listContent = React.createElement(View, {
			tag = "col padding-small gap-small",
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
		}, renderSkeletons())
	elseif flag2 then
		listContent = React.createElement(ScrollView, {
			scroll = {
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				CanvasSize = UDim2.new(1, 0, 0, 0),
				ScrollingDirection = Enum.ScrollingDirection.Y,
				scrollBarVisibility = ScrollBarVisibility.Auto,
				VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
			},
			scrollingFrameRef = ref,
			Size = UDim2.new(1, 0, 1, 0),
		}, {
			ListWrapper = React.createElement(View, {
				tag = "col gap-xlarge",
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
			}, {
				PrimarySection = React.createElement(GroupsListSection, {
					layoutOrder = 1,
					slot = "primary",
					heading = localization.primaryHeading,
					groups = groups2,
					showRank = true,
					showMemberCount = true,
					visibleIds = if flag then idSet else nil,
				}),
				OtherGroupsSection = React.createElement(GroupsListSection, {
					layoutOrder = 2,
					slot = "joined",
					heading = if #groups2 > 0 then localization.myGroupsHeading else nil,
					groups = groups,
					showRank = true,
					showMemberCount = true,
					visibleIds = if flag then idSet else nil,
				}),
			}),
		})
	end

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "col gap-xlarge",
		Size = UDim2.new(1, 0, 1, 0),
	}, {
		Header = React.createElement(GroupsListHeader, { layoutOrder = 1 }),
		Toolbar = React.createElement(GroupsListToolbar, {
			layoutOrder = 2,
			canCreateGroup = props.canCreateGroup,
			onSearchTextChanged = onSearchTextChanged,
		}),
		Disclaimer = text and React.createElement(Text, {
			LayoutOrder = 3,
			Text = text,
			tag = "content-muted text-align-x-left text-body-medium",
		}) or nil,
		List = listContent and React.createElement(View, {
			LayoutOrder = 4,
			tag = "fill",
			Size = UDim2.new(1, 0, 1, 0),
		}, { ListContent = listContent }) or nil,
	})
end

return GroupsList