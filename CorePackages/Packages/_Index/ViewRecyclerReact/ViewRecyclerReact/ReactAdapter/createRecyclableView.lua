local FFlagViewRecyclerReact084 = require(script:FindFirstAncestor("ViewRecyclerReact").Flags).FFlagViewRecyclerReact084
local FFlagViewRecyclerReact08 = require(script:FindFirstAncestor("ViewRecyclerReact").Flags).FFlagViewRecyclerReact08
local ViewRecyclerReact = script:FindFirstAncestor("ViewRecyclerReact")

local ComposedRecyclableView = require(ViewRecyclerReact.ReactAdapter.Private.ComposedRecyclableView)

local CompositionPlacement = require(ViewRecyclerReact.ReactAdapter.Private.CompositionPlacement)
local CompositionPlacementSuspended = require(ViewRecyclerReact.ReactAdapter.Private.CompositionPlacementSuspended)
local React = require(ViewRecyclerReact.Parent.React)

local RecyclableViewContext = require(ViewRecyclerReact.ReactAdapter.Private.RecyclableViewContext)
local RecyclableViewReadiness = require(ViewRecyclerReact.ReactAdapter.RecyclableViewReadiness)
local RecyclableViewRegistry = require(ViewRecyclerReact.ReactAdapter.Private.RecyclableViewRegistry)

local Signals = require(ViewRecyclerReact.Parent.Signals)
local SignalsReact = require(ViewRecyclerReact.Parent.SignalsReact)
local selectViewType = require(ViewRecyclerReact.ReactAdapter.Private.selectViewType)

local signal, signal2, RecyclableViewComponent
if not FFlagViewRecyclerReact084 then
	signal = nil
	signal2 = nil
	RecyclableViewComponent = nil
	if not FFlagViewRecyclerReact08 then
		signal = Signals.createSignal(true)
		signal2 = Signals.createSignal(false)
		local signal3 = Signals.createSignal(nil)
		local signal4 = Signals.createSignal(nil)
		local signal5 = Signals.createSignal(nil)

		local function InlineRecyclableView(props)
			local result = React.useState(function()
				local signal, set = Signals.createSignal({ get = props.itemSignal })
				local function itemSignal(p)
					return signal(p).get(p)
				end
				local signal6 = Signals.createSignal({})
				return {
					context = {
						placement = signal5,
						assignmentSignal = signal3,
						indexSignal = signal4,
						itemSignal = itemSignal,
						itemKeySignal = signal6,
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
			local metadata = RecyclableViewRegistry.getMetadata(props.viewType)
			assert(metadata ~= nil, "createRecyclableView: unknown Recyclable view type")
			return React.createElement(RecyclableViewContext.Provider, { value = result.context }, {
				Content = React.createElement(metadata.signalComponent, {
					itemSignal = result.context.itemSignal,
					pending = result2.binding,
				}),
			})
		end

		local function InlineActiveRecyclableView(props)
			local signalState = SignalsReact.useSignalState(props.active)
			if not signalState then
				return nil
			end
			return React.createElement(InlineRecyclableView, props)
		end

		local memo = React.memo(InlineActiveRecyclableView)

		function RecyclableViewComponent(props)
			local recyclableView = React.useContext(RecyclableViewContext)
			local flag = recyclableView == false
			local recyclableView2 =
				if flag or recyclableView == CompositionPlacementSuspended then nil else recyclableView
			local fn = if recyclableView2 == nil then signal5 else recyclableView2.placement
			local result = React.useState(function()
				return {}
			end)
			local ref = React.useRef(nil)
			local ref2 = React.useRef(nil)
			local ref3 = React.useRef(props.itemSignal)
			ref3.current = props.itemSignal
			local ref4 = React.useRef(props.active)
			ref4.current = props.active
			local viewType = props.viewType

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
							viewType,
							result,
							recyclableView2.assignmentSignal,
							ref3.current,
							ref.current,
							ref4.current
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
			end, { recyclableView2, fn, result, viewType })

			local itemSignal = props.itemSignal
			React.useLayoutEffect(function()
				local current = ref2.current
				if current ~= nil then
					current.setItemSignal(itemSignal)
				end
			end, { itemSignal })

			local active = props.active
			React.useLayoutEffect(function()
				local current = ref2.current
				if current ~= nil then
					current.setActive(active)
				end
			end, { active })

			local ref5 = React.useCallback(function(p)
				ref.current = p
				local current = ref2.current
				if current ~= nil then
					current.setPlaceholder(p)
				end
			end, {})

			if flag then
				return React.createElement(memo, {
					active = active,
					itemSignal = itemSignal,
					viewType = viewType,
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
	end
end

local function createRecyclableView(signalComponent, options)
	local options2 = options or {}
	local readiness = options2.readiness or RecyclableViewReadiness.ReadyOnAssignment
	assert(
		readiness == RecyclableViewReadiness.ReadyOnAssignment or readiness == RecyclableViewReadiness.ReadyOnCommit,
		"createRecyclableView: readiness must be ReadyOnAssignment or ReadyOnCommit"
	)

	local fn
	local v
	if FFlagViewRecyclerReact084 then
		fn = nil
	else
		fn = nil
		v = nil
		if not FFlagViewRecyclerReact08 then
			v = {}
		end
	end

	local function RecyclableViewFacade(props)
		local active = props.active
		local result
		local v2
		if FFlagViewRecyclerReact084 then
			result = React.useMemo(function()
				return selectViewType(active == nil or active, fn)
			end, { active })
		else
			result = nil
			v2 = nil
			if FFlagViewRecyclerReact08 then
				result = React.useMemo(function()
					return selectViewType(active == nil or active, fn)
				end, { active })
			elseif type(active) == "function" then
				v2 = active
			elseif active == false then
				v2 = signal2
			else
				v2 = signal
			end
		end
		return React.createElement(
			if FFlagViewRecyclerReact084 then ComposedRecyclableView elseif FFlagViewRecyclerReact08 then ComposedRecyclableView else RecyclableViewComponent,
			{
				viewType = if FFlagViewRecyclerReact084 then result
					elseif FFlagViewRecyclerReact08 then result
					else RecyclableViewFacade,

				itemSignal = props.itemSignal,

				_definitionIdentity = if FFlagViewRecyclerReact084 then nil
					elseif FFlagViewRecyclerReact08 then nil
					else v,

				active = if FFlagViewRecyclerReact084 then nil elseif FFlagViewRecyclerReact08 then nil else v2,
			}
		)
	end

	if FFlagViewRecyclerReact084 then
		fn = function(flag)
			return if flag then RecyclableViewFacade else nil
		end
	elseif FFlagViewRecyclerReact08 then
		fn = function(flag)
			return if flag then RecyclableViewFacade else nil
		end
	end

	RecyclableViewRegistry.register(RecyclableViewFacade, {
		readiness = readiness,
		hideWhilePending = options2.hideWhilePending ~= false,
		signalComponent = signalComponent,
	})
	return RecyclableViewFacade
end

return createRecyclableView