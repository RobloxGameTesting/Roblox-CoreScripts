local RecycledInlineLayout = script:FindFirstAncestor("RecycledInlineLayout")
local parent = RecycledInlineLayout.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Signals = require(parent.Signals)

local RunService = game:GetService("RunService")
local ViewRecyclerReact = require(parent.ViewRecyclerReact)

local Reactive = require(RecycledInlineLayout.Utils.Reactive)
local Types = require(RecycledInlineLayout.Types)
local ViewTypes = require(RecycledInlineLayout.Adapter.ViewTypes)
local flatten = require(RecycledInlineLayout.Layout.flatten)
local layout = require(RecycledInlineLayout.Layout.layout)
local measureText = require(RecycledInlineLayout.Measure.measureText)
local uiScale = require(RecycledInlineLayout.Utils.uiScale)
local Reconcile = require(RecycledInlineLayout.Layout.Reconcile)
local warnOnce = require(RecycledInlineLayout.Utils.warnOnce)

local v = table.freeze({})

local function createSpanStore(definition)
	local getters = {}
	local dict = {}
	for k, state in definition.state do
		getters[k], dict[k] = Signals.createSignal(state)
	end
	return {
		getters = getters,
		set = function(rows: string, value)
			local fn = dict[rows]
			assert(fn ~= nil, `{definition.name} has no Span state "{rows}"`)
			fn(value)
		end,
	}
end

local function createLayoutController(inputs, rectPlacement, setState)
	local signal, setWidth = Signals.createSignal(0)
	local signal2, fn = Signals.createSignal(0)
	local valuesByKey = {}
	local valuesByKey2 = {}
	local valuesByKey3 = {}

	local valuesByKey4 = {}

	local valuesByKey5 = {}
	local dict = {}

	local valuesByKey6 = {}
	local valuesByKey7 = {}
	local dict2 = {}
	local sizesByLeafKey = {}
	local signal3, fn2 = Signals.createSignal(0)
	local debounce = false

	local state

	local function sameLayoutProps(props, props2, props3): boolean
		for k, item in props do
			if item.layout ~= "none" and not item.equals(props2[k], props3[k]) then
				return false
			end
		end
		return true
	end

	local function reportedSize(leafKey: string, props) -- 1 equivalent call inferred from this helper
		local value = valuesByKey6[leafKey]
		local entry = dict2[leafKey]
		if value == nil or entry == nil or not sameLayoutProps(entry.definition.props, value.props, props) then
			return nil
		end
		return value.size
	end

	local function scheduleRelayout() -- 1 equivalent call inferred from this helper
		if debounce then
			return
		end
		debounce = true
		task.defer(function()
			debounce = false
			fn2(function(x)
				return x + 1
			end)
		end)
	end

	local function reporterFor(leafKey: string) -- 1 equivalent call inferred from this helper
		local v = valuesByKey7[leafKey]
		if v == nil then
			v = function(size: Vector2)
				local entry = dict2[leafKey]
				if entry == nil then
					return
				end
				local size2 = reportedSize(leafKey, entry.props) -- inferred equivalent call
				valuesByKey6[leafKey] = { size = size, props = entry.props }
				if size2 == size or size2 == nil and sizesByLeafKey[leafKey] == size then
					return
				end
				scheduleRelayout() -- inferred equivalent call
			end
			valuesByKey7[leafKey] = v
		end
		return v
	end

	local function syncSubscriptions(maxWidthSet)
		for k in maxWidthSet do
			if valuesByKey[k] == nil then
				valuesByKey[k] = React.__subscribeToBinding(k, function()
					fn(function(x)
						return x + 1
					end)
				end)
			end
		end
		for k, value in valuesByKey do
			if not maxWidthSet[k] then
				value()
				valuesByKey[k] = nil
			end
		end
	end

	local function trampolineFor(text: string) -- 1 equivalent call inferred from this helper
		local v = dict[text]
		if v == nil then
			v = function(...)
				local value = valuesByKey5[text]
				if value ~= nil then
					return value(...)
				end
				return nil
			end
			dict[text] = v
		end
		return v
	end

	local function withTrampolines(key: string, props, props2)
		local v
		for k, item in props do
			if item.delivery == "callback" and props2[k] ~= nil then
				v = v or table.clone(props2)
				v[k] = trampolineFor(("%*\0%*"):format(key, k)) -- inferred equivalent call
			end
		end
		return v or props2
	end

	local function recordCallbacks(items)
		local set = {}
		local function record(key: string, props, props2)
			for k, item in props do
				if item.delivery == "callback" then
					local text = ("%*\0%*"):format(key, k)
					valuesByKey5[text] = props2[k]
					set[text] = true
				end
			end
		end
		for _, item in items do
			if item.type == "Leaf" then
				record(item.key, item.definition.props, item.props)
				for _, span in item.spans do
					record(span.key, span.definition.props, span.props)
				end
			end
		end
		for k in valuesByKey5 do
			if not set[k] then
				valuesByKey5[k] = nil
				dict[k] = nil
			end
		end
	end

	local function rowsFor(key: string, rows, dict)
		dict[key] = true
		local value = valuesByKey4[key]
		if value == nil then
			local binding, set = React.createBinding(rows)
			value = { binding = binding, set = set, capacity = 0 }
			valuesByKey4[key] = value
		else
			value.set(rows)
		end
		value.capacity = math.max(value.capacity, #rows)
		return value
	end

	local function spanStoreFor(span, dict) -- 1 equivalent call inferred from this helper
		dict[span.key] = true
		local v = valuesByKey2[span.key]
		if v == nil then
			v = createSpanStore(span.definition)
			valuesByKey2[span.key] = v
		end
		return v
	end

	local function sameProps(specs, props, props2): boolean -- 1 equivalent call inferred from this helper
		for k, spec in specs do
			if not spec.equals(props[k], props2[k]) then
				return false
			end
		end
		return true
	end

	local function cachedItem(key: string, data, dict)
		dict[key] = true
		local value = valuesByKey3[key]
		if
			value ~= nil
			and value.specs == data.specs
			and value.spanState == data.spanState
			and value.rows == data.rows
			and value.rowCapacity == data.rowCapacity
			and value.reportSize == data.reportSize
			and sameProps(data.specs, value.props, data.props) -- inferred equivalent call
		then
			return value
		end
		valuesByKey3[key] = data
		return data
	end

	local function toSlots(result)
		local slots = table.create(#result.fragments + #result.decorations)
		local dict = {}
		local dict3 = {}
		local dict4 = {}
		for _, decoration in result.decorations do
			local result2 = spanStoreFor(decoration.span, dict3) -- inferred equivalent call
			local value = rowsFor(decoration.key, decoration.rows, dict4)
			local span = decoration.span
			table.insert(slots, {
				key = decoration.key,
				viewType = ViewTypes.getViewType(decoration.definition),
				item = cachedItem(decoration.key, {
					key = decoration.key,
					kind = decoration.definition.name,
					specs = span.definition.props,
					props = withTrampolines(span.key, span.definition.props, span.props),
					spanState = result2.getters,
					setSpanState = result2.set,
					rows = value.binding,
					rowCapacity = value.capacity,
					diagnostics = inputs.emit,
				}, dict),
				position = decoration.position,
				size = decoration.size,
				zIndex = 1,
			})
		end
		for _, fragment in result.fragments do
			table.insert(slots, {
				key = fragment.key,
				viewType = ViewTypes.getViewType(fragment.definition),
				item = cachedItem(fragment.key, {
					key = fragment.key,
					kind = fragment.definition.name,
					specs = fragment.definition.props,
					props = withTrampolines(fragment.leafKey, fragment.definition.props, fragment.props),

					reportSize = if fragment.definition.split == nil and dict2[fragment.leafKey] ~= nil
						then reporterFor(fragment.leafKey) -- inferred equivalent call
						else nil,

					diagnostics = inputs.emit,
				}, dict),
				position = fragment.position,
				size = fragment.size,
				zIndex = 2,
			})
		end
		for k in valuesByKey3 do
			if not dict[k] then
				valuesByKey3[k] = nil
			end
		end
		for k in valuesByKey2 do
			if not dict3[k] then
				valuesByKey2[k] = nil
			end
		end
		for k in valuesByKey4 do
			if not dict4[k] then
				valuesByKey4[k] = nil
			end
		end
		return slots
	end

	local function run(p, p2: number, tokens)
		local elements = inputs.elements(p)
		local sizing = inputs.sizing(p)
		local alignment = inputs.alignment(p)
		local padding = inputs.padding(p)
		signal2(p)
		local reportVersion = signal3(p)

		local maxWidthSet = {}
		local function read(maxWidth) -- 1 equivalent call inferred from this helper
			if Reactive.isBinding(maxWidth) then
				maxWidthSet[maxWidth] = true
				return maxWidth:getValue()
			elseif Reactive.isSignal(maxWidth) then
				return maxWidth(p)
			end
			return maxWidth
		end
		local items = flatten(elements, read)
		table.clear(dict2)
		for _, item in items do
			if item.type == "Leaf" then
				dict2[item.key] = item
			end
		end
		for k in valuesByKey6 do
			if dict2[k] == nil then
				valuesByKey6[k] = nil
			end
		end
		for k in valuesByKey7 do
			if dict2[k] == nil then
				valuesByKey7[k] = nil
			end
		end

		local width = if sizing.fit then read(sizing.maxWidth) or 0 else signal(p) -- inferred equivalent call
		syncSubscriptions(maxWidthSet)
		if width <= 0 then
			return
		end

		local padding2 = if padding then padding.Offset else p2

		local v = state ~= nil
			and (
				state.width == width
				or not state.result.wrapped
					and width >= state.result.naturalWidth
					and (sizing.fit or alignment == nil or alignment == Enum.HorizontalAlignment.Left)
			)

		local v2 = state ~= nil
			and v
			and state.fit == sizing.fit
			and state.mergeText == sizing.mergeText
			and state.alignment == alignment
			and state.padding == padding2
			and state.reportVersion == reportVersion
		recordCallbacks(items)
		if v2 and Reconcile.sameContent(state.items, items) then
			state.items = items
			state.width = width
			return
		end

		local result

		if v2 and not sizing.mergeText and not Reconcile.needsRelayout(state.items, items) then
			result = Reconcile.rebind(state.result, items)
		else
			result = layout(items, width, {
				HorizontalAlignment = alignment,
				VerticalPadding = padding2,
				fitContent = sizing.fit,
				mergeText = sizing.mergeText,
			}, {
				measureText = inputs.latest.measureText,
				tokens = tokens,
				reportedSize = reportedSize,
			})
			inputs.emit({ type = "layoutPass" })
			table.clear(sizesByLeafKey)
			for _, fragment in result.fragments do
				sizesByLeafKey[fragment.leafKey] = fragment.size
			end
		end

		rectPlacement.sync(toSlots(result))
		setState({ fit = sizing.fit, width = result.contentWidth, height = result.height })
		state = {
			items = items,
			result = result,
			width = width,
			fit = sizing.fit,
			mergeText = sizing.mergeText,
			alignment = alignment,
			padding = padding2,
			reportVersion = reportVersion,
		}
	end

	local function destroy()
		for _, value in valuesByKey do
			value()
		end
		table.clear(valuesByKey)
	end

	return {
		run = run,
		setWidth = setWidth,
		destroy = destroy,
	}
end

local function offsetWidth(guiObject) -- 3 equivalent calls inferred from this helper
	local result = uiScale(guiObject)
	return if result == 0 then 0 else guiObject.AbsoluteSize.X / result
end

local function InlineLayoutHost(props)
	local inputs = props.inputs
	local tokens = Foundation.Hooks.useTokens()
	local ref = React.useRef(nil)
	local rectPlacement = ViewRecyclerReact.useRectPlacement(ref)
	local state, setState = React.useBinding({ fit = false, width = 0, height = 0 })
	local ref2 = React.useRef(nil)
	local small = tokens.Gap.Small

	React.useLayoutEffect(function()
		local layoutController = createLayoutController(inputs, rectPlacement, setState)
		ref2.current = layoutController
		local current = ref.current
		local connection
		if current ~= nil then
			local width = offsetWidth(current) -- inferred equivalent call
			layoutController.setWidth(width)

			if width == 0 and not current:IsDescendantOf(game) and not inputs.sizing(false).fit then
				local count = 0
				local heartbeatConnection
				heartbeatConnection = RunService.Heartbeat:Connect(function()
					local width = offsetWidth(current) -- inferred equivalent call
					if current:IsDescendantOf(game) then
						count += 1
					end
					if width > 0 or count > 60 then
						heartbeatConnection:Disconnect()
						connection = nil
						layoutController.setWidth(width)
					end
				end)
				connection = heartbeatConnection
			end
		end
		local effect = Signals.createEffect(function(p)
			layoutController.run(p, small, tokens)
		end)
		return function()
			if connection ~= nil then
				connection:Disconnect()
			end
			effect()
			layoutController.destroy()
			ref2.current = nil
		end
	end, { inputs, rectPlacement, small, tokens })

	React.useLayoutEffect(function()
		inputs.emit({ type = "hostRender" })
	end)

	local callback = React.useCallback(function(guiObject)
		local current = ref2.current
		if current ~= nil then
			current.setWidth(offsetWidth(guiObject)) -- inferred equivalent call
		end
	end, {})

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = state:map(function(data): UDim2
			if data.fit then
				return UDim2.fromOffset(math.ceil(data.width), data.height)
			end
			return UDim2.new(1, 0, 0, data.height)
		end),
		ref = ref,
		[React.Change.AbsoluteSize] = callback,
	})
end

local memo = React.memo(InlineLayoutHost)

local function poolKind(itemViewType) -- 1 equivalent call inferred from this helper
	return ViewTypes.getName(itemViewType) or "unknown"
end

local function InlineLayout(data)
	local elements = data.elements
	if data.Elements ~= nil then
		warnOnce("RecycledInlineLayout: InlineLayout ignores `Elements`, the old InlineLayout's prop; pass `elements`")
	elseif elements == nil then
		warnOnce("RecycledInlineLayout: InlineLayout has no `elements`, so it shows nothing")
	end
	local elements2 = elements or v
	local inputs = React.useState(function()
		local signal, setElements = Signals.createSignal(elements2)
		local signal2, setAlignment = Signals.createSignal(data.HorizontalAlignment)
		local signal3, setPadding = Signals.createSignal(data.VerticalPadding)
		local signal4, setSizing = Signals.createSignal(
			{ fit = data.width == "fit", maxWidth = data.maxWidth, mergeText = data.mergeText == true },
			function(a, b)
				return a.fit == b.fit and a.maxWidth == b.maxWidth and a.mergeText == b.mergeText
			end
		)
		local latest = { diagnostics = data.__diagnostics, measureText = data.__measureText or measureText }
		return {
			elements = signal,
			setElements = setElements,
			alignment = signal2,
			setAlignment = setAlignment,
			padding = signal3,
			setPadding = setPadding,
			sizing = signal4,
			setSizing = setSizing,
			latest = latest,
			emit = function(p)
				local diagnostics = latest.diagnostics
				if diagnostics ~= nil then
					diagnostics(p)
				end
			end,
		}
	end)

	inputs.latest.diagnostics = data.__diagnostics
	React.useLayoutEffect(function()
		inputs.latest.measureText = data.__measureText or measureText
		inputs.setAlignment(data.HorizontalAlignment)
		inputs.setPadding(data.VerticalPadding)
		inputs.setSizing({ fit = data.width == "fit", maxWidth = data.maxWidth, mergeText = data.mergeText == true })
		inputs.setElements(elements2)
	end)

	local diagnostics = React.useCallback(function(data)
		if data.kind == "poolChanged" then
			inputs.emit({ type = "pool", action = data.action, kind = poolKind(data.itemViewType) }) -- inferred equivalent call
		end
	end, {})

	local maxPoolSize = data.maxPoolSize or 8

	local element = React.useMemo(function()
		return React.createElement(ViewRecyclerReact.RecyclingScope, {
			maxPoolSize = maxPoolSize,
			diagnostics = diagnostics,
		}, {
			Host = React.createElement(memo, { inputs = inputs }),
		})
	end, { inputs, maxPoolSize, diagnostics })
	return element
end

return InlineLayout