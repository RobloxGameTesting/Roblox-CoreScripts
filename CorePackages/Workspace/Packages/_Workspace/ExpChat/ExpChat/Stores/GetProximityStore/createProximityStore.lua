local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Signals = require(parent.Signals)

local createSignal = Signals.createSignal

local function createProximityStore()
	local dict = {}

	local options = {
		isInsideRenderDistance = false,
		isInsideMaximizeDistance = false,
	}

	local function getKey(p): string -- 3 equivalent calls inferred from this helper
		return tostring(p)
	end

	local function getUserProximityState(p) -- 1 equivalent call inferred from this helper
		local key = getKey(p) -- inferred equivalent call
		if not dict[key] then
			local signal, setter = createSignal(options)
			dict[key] = { getter = signal, setter = setter }
		end
		return dict[key].getter
	end

	local function updateProximity(p, isInsideRenderDistance: boolean, isInsideMaximizeDistance: boolean)
		local key = getKey(p) -- inferred equivalent call
		if not dict[key] then
			getUserProximityState(p) -- inferred equivalent call
		end

		dict[key].setter({
			isInsideRenderDistance = isInsideRenderDistance,
			isInsideMaximizeDistance = isInsideMaximizeDistance,
		})
	end

	local function removeUser(p)
		local key = getKey(p) -- inferred equivalent call
		if dict[key] then
			dict[key].setter(options)
			dict[key] = nil
		end
	end

	return {
		getUserProximityState = getUserProximityState,
		updateProximity = updateProximity,
		removeUser = removeUser,
	}
end

return createProximityStore