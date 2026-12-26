local RunService = game:GetService("RunService")

local SignalsUtils = script:FindFirstAncestor("SignalsUtils")
local parent = SignalsUtils.Parent
local Signals = require(parent.Signals)

local object = setmetatable({}, { __mode = "v" })
local heartbeatConnection

local function maybeDisconnect() -- 1 equivalent call inferred from this helper
	if next(object) == nil and heartbeatConnection then
		heartbeatConnection:Disconnect()
		heartbeatConnection = nil
	end
end

local function onHeartbeat()
	maybeDisconnect() -- inferred equivalent call
	if not heartbeatConnection then
		return
	end

	local now = os.clock()
	for i, v in object do
		if i <= now - v.lastTick then
			v.lastTick = now
			v.setter(DateTime.now().UnixTimestamp)
		end
	end
end

local function ensureConnection() -- 1 equivalent call inferred from this helper
	if not heartbeatConnection then
		heartbeatConnection = RunService.Heartbeat:Connect(onHeartbeat)
	end
end

local function createCurrentTimeSignal(value: number?)
	local key = value or 30

	if not object[key] then
		local signal, setter = Signals.createSignal(DateTime.now().UnixTimestamp)
		object[key] = {
			getter = signal,
			setter = setter,
			lastTick = os.clock(),
		}
		ensureConnection() -- inferred equivalent call
	end

	local entry = object[key]

	return function(p)
		return entry.getter(p)
	end
end

return createCurrentTimeSignal