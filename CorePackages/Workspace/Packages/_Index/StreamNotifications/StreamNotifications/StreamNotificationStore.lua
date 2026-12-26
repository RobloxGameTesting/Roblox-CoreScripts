local StreamNotifications = script:FindFirstAncestor("StreamNotifications")
local parent = StreamNotifications.Parent
local Signals = require(parent.Signals)

local signal, setStreamPresented = Signals.createSignal(false)

local signal2, setActiveBellId = Signals.createSignal(nil)

local function isBellActive(flag: boolean, kind: string?, p: string?, flag2: boolean?, flag3: boolean?): boolean
	if not flag or flag3 == false then
		return false
	end
	if kind == "StreamNotificationPrimaryBell" then
		return flag2 == true
	end
	if kind == p then
		return true
	end

	return kind == nil and flag2 == true
end

return {
	setStreamPresented = setStreamPresented,
	getStreamPresented = signal,
	getActiveBellId = signal2,
	setActiveBellId = setActiveBellId,
	PrimaryBellId = "StreamNotificationPrimaryBell",

	isBellActive = isBellActive,
}