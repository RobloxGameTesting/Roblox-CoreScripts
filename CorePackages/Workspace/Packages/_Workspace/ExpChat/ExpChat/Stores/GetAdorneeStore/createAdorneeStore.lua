local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Signals = require(parent.Signals)

local createSignal = Signals.createSignal

local function findFirstChildByNameAndClass(instance, name: string, className: string)
	if not instance then
		return nil
	end
	for _, child in ipairs(instance:GetChildren()) do
		if child.Name == name and child:IsA(className) then
			return child
		end
	end
	return nil
end

local function createAdorneeStore()
	local dict = {}

	local function getKey(p): string -- 4 equivalent calls inferred from this helper
		return tostring(p)
	end

	local function getAdornee(p) -- 1 equivalent call inferred from this helper
		local key = getKey(p) -- inferred equivalent call
		if not dict[key] then
			local signal, setter = createSignal(nil)
			dict[key] = { getter = signal, setter = setter }
		end
		return dict[key].getter
	end

	local function handleAdorneeAdded(p, instance, p2)
		local key = getKey(p) -- inferred equivalent call
		local firstChild = findFirstChildByNameAndClass(instance, "Head", "BasePart")
		local v = if p2.Health == 0 then firstChild else instance

		if not dict[key] then
			getAdornee(p) -- inferred equivalent call
		end

		dict[key].setter(v)
	end

	local function handleHumanoidDied(humanoid)
		local key = getKey(humanoid) -- inferred equivalent call

		if dict[key] then
			local getter = dict[key].getter(false)

			local firstChild
			if getter then
				firstChild = findFirstChildByNameAndClass(getter, "Head", "BasePart") or getter
			end

			dict[key].setter(firstChild)
		end
	end

	local function handlePlayerRemoved(player)
		local key = getKey(player) -- inferred equivalent call
		if dict[key] then
			dict[key].setter(nil)
		end

		dict[key] = nil
	end

	return {
		getAdornee = getAdornee,
		handleAdorneeAdded = handleAdorneeAdded,
		handleHumanoidDied = handleHumanoidDied,
		handlePlayerRemoved = handlePlayerRemoved,
	}
end

return createAdorneeStore