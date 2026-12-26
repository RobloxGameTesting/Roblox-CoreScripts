local ViewRecyclerReact = script:FindFirstAncestor("ViewRecyclerReact")

local CompositionPlacement = require(script.Parent.CompositionPlacement)
local React = require(ViewRecyclerReact.Parent.React)
local RecyclableViewContext = require(script.Parent.RecyclableViewContext)
local RecyclableViewRegistry = require(script.Parent.RecyclableViewRegistry)
local Signals = require(ViewRecyclerReact.Parent.Signals)
local SignalsReact = require(ViewRecyclerReact.Parent.SignalsReact)

local signal = Signals.createSignal(nil)
local signal2 = Signals.createSignal(nil)
local signal3 = Signals.createSignal(nil)

local function InlineRecyclableView(props)
	local result = React.useState(function()
		local signal4, set = Signals.createSignal({ get = props.itemSignal })
		local function itemSignal(p)
			return signal4(p).get(p)
		end
		local signal5 = Signals.createSignal({})
		return {
			context = {
				placement = signal3,
				assignmentSignal = signal,
				indexSignal = signal2,
				itemSignal = itemSignal,
				itemKeySignal = signal5,
			},
			set = set,
			source = props.itemSignal,
		}
	end)
	if result.source ~= props.itemSignal then
		result.source = props.itemSignal
		result.set({ get = props.itemSignal })
	end
	local result2 = React.useState(function()
		local binding = React.createBinding(false)
		return { binding = binding }
	end)
	return React.createElement(RecyclableViewContext.Provider, { value = result.context }, {
		Content = React.createElement(props.metadata.signalComponent, {
			itemSignal = result.context.itemSignal,
			pending = result2.binding,
		}),
	})
end

local function InlineSelectedRecyclableView(props)
	local viewType = props.viewType
	local result = React.useMemo(function()
		return function(p)
			local viewType2 = viewType(p)
			if viewType2 == nil then
				return nil
			end
			local metadata = RecyclableViewRegistry.getMetadata(viewType2)
			assert(metadata ~= nil, "createRecyclableView: unknown Recyclable view type")
			return metadata
		end
	end, { viewType })
	local metadata = SignalsReact.useSignalState(result)
	if metadata == nil then
		return nil
	end
	return React.createElement(InlineRecyclableView, {
		metadata = metadata,
		itemSignal = props.itemSignal,
	})
end

local memo = React.memo(InlineSelectedRecyclableView)

local function ComposedRecyclableView(props)
	local recyclableView = React.useContext(RecyclableViewContext)
	local flag = recyclableView == false
	local recyclableView2 = if flag then nil else recyclableView
	local fn = if recyclableView2 == nil then signal3 else recyclableView2.placement
	local result = React.useState(function()
		return {}
	end)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(props.itemSignal)
	ref3.current = props.itemSignal
	local ref4 = React.useRef(props.viewType)
	ref4.current = props.viewType

	React.useLayoutEffect(function()
		local lastValue
		local effect = Signals.createEffect(function(p)
			local result2 = fn(p)
			if result2 == lastValue then
				return
			end
			lastValue = result2
			local current = ref2.current
			if current ~= nil then
				ref2.current = nil
				current.unregister()
			end
			if recyclableView2 ~= nil and result2 ~= nil then
				ref2.current = result2.register(
					ref4.current,
					result,
					recyclableView2.assignmentSignal,
					ref3.current,
					ref.current
				)
			end
		end)
		return function()
			effect()
			local current = ref2.current
			if current ~= nil then
				ref2.current = nil
				current.unregister()
			end
		end
	end, { recyclableView2, fn, result })

	local itemSignal = props.itemSignal
	React.useLayoutEffect(function()
		local current = ref2.current
		if current ~= nil then
			current.setItemSignal(itemSignal)
		end
	end, { itemSignal })

	local viewType = props.viewType
	React.useLayoutEffect(function()
		local current = ref2.current
		if current ~= nil then
			current.setViewType(viewType)
		end
	end, { viewType })

	local ref5 = React.useCallback(function(p)
		ref.current = p
		local current = ref2.current
		if current ~= nil then
			current.setPlaceholder(p)
		end
	end, {})

	if flag then
		return React.createElement(memo, {
			viewType = viewType,
			itemSignal = itemSignal,
		})
	end

	return React.createElement("Frame", {
		Name = "RecyclableView",
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(),
		ref = ref5,
	})
end

return ComposedRecyclableView