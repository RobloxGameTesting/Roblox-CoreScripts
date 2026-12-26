local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Signals = require(parent.Signals)

local function createDragTravelTracker()
	local signal, fn = Signals.createSignal(Vector2.zero)
	local currentInput
	local vector2 = Vector2.zero

	local function reset() -- 1 equivalent call inferred from this helper
		currentInput = nil
		fn(Vector2.zero)
	end

	return {
		getTravel = signal,
		began = function(input)
			if input.UserInputType ~= Enum.UserInputType.Touch then
				return
			end
			currentInput = input
			vector2 = Vector2.new(input.Position.X, input.Position.Y)
		end,
		moved = function(p)
			if p ~= currentInput then
				return
			end
			fn(Vector2.new(p.Position.X, p.Position.Y) - vector2)
		end,
		ended = function(input)
			if input ~= currentInput then
				return
			end
			reset() -- inferred equivalent call
		end,
		reset = reset,
	}
end

return createDragTravelTracker