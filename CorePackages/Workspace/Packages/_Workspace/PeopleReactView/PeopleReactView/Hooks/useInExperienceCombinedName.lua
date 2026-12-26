local PeopleReactView = script:FindFirstAncestor("PeopleReactView")
local parent = PeopleReactView.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local useGetPeopleService = require(PeopleReactView.Hooks.useGetPeopleService)

local function useInExperienceCombinedName(p: number, p2: string)
	local PeopleListStore = useGetPeopleService("PeopleListStore")

	local profile = React.useMemo(function()
		return PeopleListStore.getProfile(p)
	end, { p })

	local signalBinding = SignalsReact.useSignalBinding(profile)

	return signalBinding:map(function(text)
		return if text and string.len(text) > 0 then text else p2
	end)
end

return useInExperienceCombinedName