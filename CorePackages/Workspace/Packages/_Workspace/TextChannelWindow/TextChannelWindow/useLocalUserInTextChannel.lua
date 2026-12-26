local Package = script.Parent.Parent

local React = require(Package.React)
local useEventConnection = require(Package.ReactUtils).useEventConnection
local isLocalUserInTextChannel = require(script.Parent.isLocalUserInTextChannel)

local function useLocalUserInTextChannel(instance, userId: string)
	local state, setState = React.useState(function()
		return isLocalUserInTextChannel(instance, userId)
	end)

	React.useEffect(function()
		setState(isLocalUserInTextChannel(instance, userId))
	end, { instance, userId })

	local function onMembershipChanged()
		setState(isLocalUserInTextChannel(instance, userId))
	end

	useEventConnection(
		if instance then instance.ChildAdded else nil,
		onMembershipChanged,
		{ instance, userId }
	)
	useEventConnection(
		if instance then instance.ChildRemoved else nil,
		onMembershipChanged,
		{ instance, userId }
	)

	return state
end

return useLocalUserInTextChannel