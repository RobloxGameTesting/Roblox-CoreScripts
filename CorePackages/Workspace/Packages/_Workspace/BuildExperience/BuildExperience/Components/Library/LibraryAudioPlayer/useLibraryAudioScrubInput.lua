local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local UserInputService = game:GetService("UserInputService")

local function isPointerPress(input): boolean -- 1 equivalent call inferred from this helper
	return input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1
end

local function useLibraryAudioScrubInput(current)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(current)
	ref3.current = current

	local function progressAt(position: Vector3): number -- 3 equivalent calls inferred from this helper
		local current = ref.current
		if current == nil or current.AbsoluteSize.X <= 0 then
			return 0
		end
		return math.clamp((position.X - current.AbsolutePosition.X) / current.AbsoluteSize.X, 0, 1)
	end

	local function stop() -- 2 equivalent calls inferred from this helper
		local current = ref2.current
		if current == nil then
			return
		end
		ref2.current = nil
		for _, connection in current.connections do
			connection:Disconnect()
		end
	end

	local function finish() -- 2 equivalent calls inferred from this helper
		if ref2.current == nil then
			return
		end
		stop() -- inferred equivalent call
		local onScrubEnded = ref3.current.onScrubEnded
		if onScrubEnded ~= nil then
			onScrubEnded()
		end
	end

	local callback = React.useCallback(function(_, input)
		local current = ref3.current
		if current.onScrub == nil or not isPointerPress(input) then -- inferred equivalent call
			return
		end
		finish() -- inferred equivalent call
		local isTouch = input.UserInputType == Enum.UserInputType.Touch
		local function isSamePointer(input2, flag: boolean): boolean -- 2 equivalent calls inferred from this helper
			if isTouch then
				return input2 == input
			end
			return input2.UserInputType == (if flag then Enum.UserInputType.MouseMovement else Enum.UserInputType.MouseButton1)
		end
		ref2.current = {
			connections = {
				UserInputService.InputChanged:Connect(function(input)
					local onScrub = ref3.current.onScrub
					if onScrub ~= nil and isSamePointer(input, true) then -- inferred equivalent call
						onScrub(progressAt(input.Position)) -- inferred equivalent call
					end
				end),
				UserInputService.InputEnded:Connect(function(input)
					if not isSamePointer(input, false) then -- inferred equivalent call
						return
					end
					local onScrub = ref3.current.onScrub
					if onScrub ~= nil then
						onScrub(progressAt(input.Position)) -- inferred equivalent call
					end
					finish() -- inferred equivalent call
				end),
				UserInputService.WindowFocusReleased:Connect(finish),
			},
		}
		if current.onScrubStarted ~= nil then
			current.onScrubStarted()
		end
		current.onScrub(progressAt(input.Position)) -- inferred equivalent call
	end, {})

	React.useEffect(function()
		return function()
			stop() -- inferred equivalent call
		end
	end, {})

	return ref, callback
end

return useLibraryAudioScrubInput