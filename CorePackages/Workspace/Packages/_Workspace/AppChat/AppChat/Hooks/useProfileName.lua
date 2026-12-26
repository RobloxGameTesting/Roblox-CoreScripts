local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local DataHydration = require(parent.DataHydration)
local React = require(parent.React)

local useProfileNames = require(AppChat.Hooks.useProfileNames)

local function useProfileName(key: string?)
	local result = React.useMemo(function()
		return if key then { key } else {}
	end, { key })
	local profileNames = useProfileNames(result)

	return React.useMemo(function()
		local name = if key then profileNames.namesByUserId[key] else nil
		return {
			status = profileNames.status,
			combinedName = if name then name.combinedName else nil,
			username = if name then name.username else nil,
		}
	end, { profileNames, key })
end

return useProfileName