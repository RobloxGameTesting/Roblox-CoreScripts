local Immutable = require(script.Parent.Parent.Immutable)

local SetActiveTab = require(script.Parent.Parent.Actions.SetActiveTab)
local SetTabList = require(script.Parent.Parent.Actions.SetTabList)

local FFlagDevConsoleTabReselectKeepsClientView = require(script.Parent.Flags.FFlagDevConsoleTabReselectKeepsClientView)

return function(p, data)
	local v = p or {
		isDeveloperView = false,
		isClientView = true,

		tabList = {},
		currTabIndex = nil,
	}

	if data.type == SetActiveTab.name then
		if v.tabList[data.newTabIndex] then
			local state = {
				currTabIndex = data.newTabIndex,
				isClientView = data.isClientView,
			}

			if v.currTabIndex ~= data.newTabIndex then
				state.isClientView = true
			end

			if FFlagDevConsoleTabReselectKeepsClientView and state.isClientView == nil then
				state.isClientView = true
			end

			local joinedDictionaries = Immutable.JoinDictionaries(v, state)

			if state.isClientView == nil then
				joinedDictionaries = Immutable.RemoveFromDictionary(joinedDictionaries, "isClientView")
			end
			return joinedDictionaries
		end
	elseif data.type == SetTabList.name and data.tabList[data.initIndex] then
		local v2 = {
			currTabIndex = data.initIndex,
			tabList = data.tabList,
			isDeveloperView = data.isDeveloperView,
			isClientView = true,
		}
		return Immutable.JoinDictionaries(v, v2)
	end

	return v
end