local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Flags = require(Foundation.Utility.Flags)

local function measureAncestorScale(guiObject)
	local v = 1
	local instance = guiObject
	while instance ~= nil do
		local uiScale = instance:FindFirstChildOfClass("UIScale")
		if uiScale ~= nil and uiScale:IsA("UIScale") then
			v *= uiScale.Scale
		end
		instance = instance.Parent
	end
	return if v > 0 then v else 1
end

local function useCardBody(flag: boolean, flag2: boolean)
	local width, setWidth = React.useState(0)

	local bodyAbsoluteSize, setBodyAbsoluteSize = React.useBinding(Vector2.zero)
	local ref = React.useRef(nil)
	local state = 0
	local function fn(_: number) end
	local state2 = 1
	local function fn2(_: number) end
	local ref2 = { current = 0 }

	if Flags.FoundationCardSideMediaAspectRatio then
		state, fn = React.useState(0)
		state2, fn2 = React.useState(1)
		ref2 = React.useRef(0)
		React.useEffect(function()
			if flag2 then
				fn(ref2.current)
			end
		end, { flag2 })
	end

	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		local x = guiObject.AbsoluteSize.X
		setWidth(function(p)
			return if p == x then p else x
		end)
		if Flags.FoundationCardSideMediaAspectRatio then
			local y = guiObject.AbsoluteSize.Y
			local ancestorScale = measureAncestorScale(guiObject)
			ref2.current = y
			fn2(ancestorScale)
			if flag2 then
				fn(y)
			end
		end
	end, { flag2 })

	local onAbsoluteSizeChanged2 = React.useCallback(function(guiObject)
		onAbsoluteSizeChanged(guiObject)
		setBodyAbsoluteSize(guiObject.AbsoluteSize)
	end, { onAbsoluteSizeChanged })

	React.useEffect(function()
		if flag and ref.current ~= nil then
			setBodyAbsoluteSize(ref.current.AbsoluteSize)
		end
	end, { flag })

	local sizeProps
	if flag then
		sizeProps = {
			ref = ref,
			onAbsoluteSizeChanged = onAbsoluteSizeChanged2,
		}
	else
		sizeProps = { onAbsoluteSizeChanged = onAbsoluteSizeChanged }
	end

	return {
		width = width,
		height = state,
		scale = state2,
		bodyAbsoluteSize = bodyAbsoluteSize,
		sizeProps = sizeProps,
	}
end

return useCardBody