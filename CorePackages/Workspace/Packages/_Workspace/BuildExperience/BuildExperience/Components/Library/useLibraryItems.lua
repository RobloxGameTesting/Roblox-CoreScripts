local BuildExperience = script:FindFirstAncestor("BuildExperience")
local React = require(BuildExperience.Parent.React)
local createBuildLibraryStore = require(BuildExperience.Stores.BuildLibrary.createBuildLibraryStore)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)
local getLibraryMatches = require(script.Parent.getLibraryMatches)

local function useLibraryItems(p, p2, kind, kind2: string, count: number, p3: string?, p4: string?)
	local key = React.useMemo(function()
		return {}
	end, { p, kind or false, kind2, p3 or false, p4 or false })
	local state, setState = React.useState({ key = key, count = count })
	local count2 = if state.key == key then state.count else count
	local libraryMatches = getLibraryMatches(p2, kind, kind2, p4, kind2 ~= "")
	local len = #libraryMatches
	local v = table.move(libraryMatches, 1, math.min(count2, len), 1, {})
	local flag = count2 < len
	local ref = React.useRef({ key = key, count = count2 })
	React.useEffect(function()
		local current = ref.current
		if current.key == key and count2 > current.count then
			local addedCount = math.min(count2, len) - math.min(current.count, len)
			if addedCount > 0 then
				sendBuildExperienceEvent("LIBRARY_LOAD_MORE", { universeId = game.GameId, placeId = game.PlaceId }, {
					surface = p3 ~= nil and "Category" or "Browser",
					kind = kind or "All",
					scope = p4 ~= nil and "Folder" or "Root",
					addedCount = tostring(addedCount),
					visibleCount = tostring(math.min(count2, len)),
				})
			end
		end
		ref.current = { key = key, count = count2 }
	end, { key, count2, len, kind or false, p3 or false, p4 or false })
	local callback = React.useCallback(function()
		if flag then
			setState({ key = key, count = count2 + count })
		end
	end, { key, count2, count, flag })
	return v, flag, callback
end

return useLibraryItems