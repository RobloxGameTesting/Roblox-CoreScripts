local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local createGroupsListStore = require(Groups.Stores.createGroupsListStore)
local Types = require(Groups.Common.Types)

local function useGroupsListData(kind: string?)
	local groupsListStore = React.useMemo(function()
		return createGroupsListStore()
	end, {})

	local signalState = SignalsReact.useSignalState(groupsListStore.getState)

	React.useEffect(function()
		if not kind or kind == "" then
			groupsListStore.reset()
			return
		end

		groupsListStore.fetchGroups(kind)

		return function()
			groupsListStore.reset()
		end
	end, { groupsListStore, kind })

	return signalState
end

return useGroupsListData