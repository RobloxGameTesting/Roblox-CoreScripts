local Package = script.Parent.Parent
local parent = Package.Parent

local Cryo = require(parent.Cryo)
local Foundation = require(parent.Foundation)
local React = require(parent.React)

local NavigationType = require(Package.Enums.NavigationType)
local Signal = require(Package.Signal)
local View = Foundation.View

local useCallback = React.useCallback
local useEffect = React.useEffect
local useSnapScrollController = require(Package.Hooks.useSnapScrollController)
local useState = React.useState

return function(props)
	local state, setState = useState(Vector2.new(0, 0))

	local v = props.active == nil or props.active
	local initialIndex = props.initialIndex or 1
	local itemAbsoluteSize = props.itemAbsoluteSize or state
	local windowSize = props.windowSize or 3

	local snapScrollController, ref, ref2, v2, v3 = useSnapScrollController(
		v,
		initialIndex,
		itemAbsoluteSize,
		#props.contents
	)

	local onAbsoluteSizeChanged = useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize)
	end, {})

	useEffect(function()
		if props.onIndexChanged then
			props.onIndexChanged(snapScrollController)
		end
	end, { snapScrollController, props.onIndexChanged })

	local children = React.useMemo(function()
		return Cryo.List.map(props.contents, function(content, layoutOrder)
			if layoutOrder < snapScrollController - windowSize or layoutOrder > snapScrollController + windowSize then
				return React.createElement(View, {
					key = `PLACEHOLDER-{layoutOrder}`,
					LayoutOrder = layoutOrder,
					Size = UDim2.fromOffset(itemAbsoluteSize.X, itemAbsoluteSize.Y),
					tag = "anchor-top-center bg-action-subtle position-top-center",
				})
			end
			return props.renderContent(content, layoutOrder)
		end)
	end, { snapScrollController, itemAbsoluteSize, props.contents, props.renderContent, windowSize })

	useEffect(function()
		if not props.scrollToIndexSignal then
			return
		end

		local scrollToIndexSignalConnection = props.scrollToIndexSignal:connect(v2)
		return function()
			scrollToIndexSignalConnection:disconnect()
		end
	end, { props.scrollToIndexSignal, v2 })

	useEffect(function()
		if not props.triggerNavigationSignal then
			return
		end

		local triggerNavigationSignalConnection = props.triggerNavigationSignal:connect(v3)
		return function()
			triggerNavigationSignalConnection:disconnect()
		end
	end, { props.triggerNavigationSignal, v3 })

	return React.createElement(View, {
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		ref = ref,
		tag = "anchor-top-center bg-action-subtle position-top-center size-full",
	}, {
		MotionView = React.createElement(View, {
			LayoutOrder = 1,
			ref = ref2,
			Size = UDim2.fromScale(1, #props.contents),
			tag = "align-x-center anchor-top-center bg-action-subtle col no-clip position-top-center",
		}, children),
	})
end