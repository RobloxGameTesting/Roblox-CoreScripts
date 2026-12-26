local function createFakeSignal()
	local dict = {}
	local count = 0
	local fakeSignal = {}

	function fakeSignal.Connect(_, callback)
		count += 1
		local key = count
		dict[key] = callback
		return {
			Disconnect = function()
				dict[key] = nil
			end,
		}
	end

	function fakeSignal.fire(...)
		for _, fn in table.clone(dict) do
			fn(...)
		end
	end

	return fakeSignal
end

local function createFakeInstance(className: string, p)
	local names = {}
	local fakeSignal = createFakeSignal()
	local fakeSignal2 = createFakeSignal()
	local fakeSignal3 = createFakeSignal()

	local clone = table.clone(p)
	clone.ClassName = className
	clone.Changed = fakeSignal
	clone.ChildAdded = fakeSignal2
	clone.ChildRemoved = fakeSignal3

	function clone.GetChildren(_)
		return table.clone(names)
	end

	function clone.addChild(name)
		table.insert(names, name)
		fakeSignal2.fire(name)
	end

	function clone.removeChild(name)
		local index = table.find(names, name)
		if index then
			table.remove(names, index)
			fakeSignal3.fire(name)
		end
	end

	function clone.setProperty(key: string, property)
		clone[key] = property
		fakeSignal.fire(key)
	end

	return clone
end

local FriendsCallingEndReason = Enum.FriendsCallingEndReason
local FriendsCallingParticipantStatus = Enum.FriendsCallingParticipantStatus
local FriendsCallingPhase = Enum.FriendsCallingPhase

local function enumItem(name: string) -- 2 equivalent calls inferred from this helper
	return { Name = name }
end

local function createFakeCall(items)
	local dict = {
		CallId = "call-1",
		Phase = FriendsCallingPhase.Active,
		InitiatorUserId = 1,
		EndReason = FriendsCallingEndReason.None,
		Volume = 1,
		IsDeafened = false,
		ConversationId = "",
	}
	if items then
		for k, item in items do
			dict[k] = item
		end
	end
	return createFakeInstance("FriendsCallingInstance", dict)
end

local function createFakeParticipant(userId: number, items)
	local dict = {
		UserId = userId,
		Status = FriendsCallingParticipantStatus.Joined,
		LeaveReason = enumItem("None"), -- inferred equivalent call
		Volume = 1,
		IsLocalMuted = false,
		IsSpeaking = false,
		Error = enumItem("None"), -- inferred equivalent call
	}
	if items then
		for k, item in items do
			dict[k] = item
		end
	end
	return createFakeInstance("FriendsCallingParticipant", dict)
end

return {
	createFakeCall = createFakeCall,
	createFakeInstance = createFakeInstance,
	createFakeParticipant = createFakeParticipant,
	enumItem = enumItem,
}