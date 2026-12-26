local GameJoinCard = script:FindFirstAncestor("GameJoinCard")
local parent = GameJoinCard.Parent

local React = require(parent.React)

local prefetchGameJoinCardMedia = require(GameJoinCard.prefetchGameJoinCardMedia)

local function usePrefetchInGameFriendsMedia(items)
	local text = React.useMemo(function(): string
		if not items then
			return ""
		end
		local universeIdSet = {}
		local universeIds = {}
		for _, item in items do
			local presence = item.presence
			if not presence or presence.userPresenceType ~= "InGame" then
				continue
			end
			local universeId = tostring(presence.universeId or "")
			if universeId ~= "" and not universeIdSet[universeId] then
				universeIdSet[universeId] = true
				table.insert(universeIds, universeId)
			end
		end
		table.sort(universeIds)
		return table.concat(universeIds, ",")
	end, { items })

	React.useEffect(function()
		if text == "" then
			return
		end
		local list = {}
		for _, universeId in string.split(text, ",") do
			table.insert(list, { universeId = universeId })
		end
		prefetchGameJoinCardMedia(list)
	end, { text })
end

return usePrefetchInGameFriendsMedia