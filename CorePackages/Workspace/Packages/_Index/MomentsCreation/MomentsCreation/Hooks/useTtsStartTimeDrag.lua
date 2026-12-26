local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local React = require(parent.React)

local useCallback = React.useCallback
local useEffect = React.useEffect
local useRef = React.useRef
local useState = React.useState

local clampTtsStartTime = require(MomentsCreation.Utils.clampTtsStartTime)

local function useTtsStartTimeDrag(flag: boolean, p: number, current: number, callback, callback2, callback3)
	local ref = useRef(nil)
	local ref2 = useRef(false)
	local isSelected, setIsSelected = useState(false)

	local ref3 = useRef(current)
	local ref4 = useRef(0)

	useEffect(function()
		ref3.current = current
	end, { current })

	local callback4 = useCallback(function()
		if ref2.current then
			return
		end
		ref2.current = true
		ref4.current = ref3.current
		setIsSelected(true)
		if callback2 ~= nil then
			callback2()
		end
	end, { callback2 })

	local callback5 = useCallback(function()
		if not ref2.current then
			return
		end
		local current = ref.current
		if current == nil or p <= 0 then
			return
		end
		local product = current.DragUDim2.X.Scale * p
		callback(clampTtsStartTime(ref4.current + product, p))
	end, { p, callback })

	local callback6 = useCallback(function()
		if not ref2.current then
			return
		end
		ref2.current = false
		setIsSelected(false)
		if callback3 ~= nil then
			callback3(false)
		end
	end, { callback3 })

	useEffect(function()
		if not flag then
			return
		end
		local current = ref.current
		if current == nil then
			return
		end
		local connections = {
			current.DragStart:Connect(callback4),
			current.DragContinue:Connect(callback5),
			current.DragEnd:Connect(callback6),
		}
		return function()
			for _, connection in connections do
				connection:Disconnect()
			end

			if ref2.current then
				ref2.current = false
				setIsSelected(false)
				if callback3 ~= nil then
					callback3(true)
				end
			end
		end
	end, { flag, callback4, callback5, callback6, callback3 })

	return {
		dragDetectorRef = ref,
		isSelected = isSelected,
	}
end

return useTtsStartTimeDrag