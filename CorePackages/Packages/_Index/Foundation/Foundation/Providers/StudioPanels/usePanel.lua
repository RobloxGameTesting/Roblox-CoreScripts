local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)
local ReactUtils = require(parent.ReactUtils)

local Flags = require(Foundation.Utility.Flags)
local StudioUri = require(Foundation.Utility.Plugin.StudioUri)

local Types = require(script.Parent.Types)

local function usePanel(data)
	local ref = React.useRef(nil)
	local refToState = ReactUtils.useRefToState({
		anchorUri = data.anchorUri,
		position = data.position,
		depth = data.depth,
		parentPopoverId = data.parentPopoverId,
		isFocusable = data.isFocusable,
		initialSize = if Flags.FoundationPopoverPluginPoolReclaim then data.initialSize else nil,
	})

	local ref2 = React.useRef(data.onClose)
	ref2.current = data.onClose

	local ref3 = React.useRef(data.registerPanelAsync)
	ref3.current = data.registerPanelAsync

	local ref4 = if Flags.FoundationPopoverPluginSettleRenders then React.useRef(nil) else nil
	local v

	if Flags.FoundationPopoverPluginSettleRenders then
		local state, setState = React.useState(false)

		local callback = React.useCallback(function()
			setState(true)
			ref2.current()
		end, {})

		local state2, setState2 = React.useState(nil)
		local v2 = data.isOpen and not state
		React.useEffect(function()
			if not v2 then
				if ref.current then
					ref.current()
					ref.current = nil
				end
				ref4.current = nil
				setState2(nil)
				return nil
			end

			local current = refToState.current
			local thread = task.spawn(function()
				local success, result, current2 = pcall(
					ref3.current,
					current.anchorUri,
					current.position,
					callback,
					current.depth,
					current.parentPopoverId,
					current.isFocusable,
					if Flags.FoundationPopoverPluginPoolReclaim then current.initialSize else nil
				)

				if not success then
					setState2(nil)
					return
				end
				ref.current = current2
				ref4.current = { anchorUri = current.anchorUri, position = current.position }
				setState2(result)
			end)
			return function()
				task.cancel(thread)
			end
		end, { v2 })

		v = if not state then state2 else nil

		React.useEffect(function()
			if not data.isOpen then
				setState(false)
			end
		end, { data.isOpen })
	else
		local state, setState = React.useState(false)

		local callback = React.useCallback(function()
			setState(true)
			ref2.current()
		end, {})

		local async = ReactUtils.useAsync(function()
			if data.isOpen and not state then
				local current, current2 = ref3.current(
					refToState.current.anchorUri,
					refToState.current.position,
					callback,
					refToState.current.depth,
					refToState.current.parentPopoverId,
					refToState.current.isFocusable,
					if Flags.FoundationPopoverPluginPoolReclaim then refToState.current.initialSize else nil
				)
				ref.current = current2
				return current
			end

			if ref.current then
				ref.current()
				ref.current = nil
			end

			return nil
		end, { data.isOpen, refToState, state })

		v = if not state and async.status == "ok" then async.value else nil

		React.useEffect(function()
			if not data.isOpen then
				setState(false)
			end
		end, { data.isOpen })
	end

	if Flags.FoundationPopoverPluginSettleRenders then
		React.useEffect(function()
			if not v then
				return nil
			end

			local current = ref4.current
			if current and current.anchorUri == data.anchorUri and current.position == data.position then
				return nil
			end
			ref4.current = { anchorUri = data.anchorUri, position = data.position }
			local thread = task.spawn(function()
				v.updateAsync({
					targetWidgetUri = data.anchorUri,
					targetAnchorPoint = data.position.targetAnchorPoint,
					subjectAnchorPoint = data.position.subjectAnchorPoint,
					offset = data.position.offset,
				})
			end)
			return function()
				task.cancel(thread)
			end
		end, { v, data.anchorUri, data.position })
	else
		ReactUtils.useAsync(function()
			if not v then
				return nil
			end
			v.updateAsync({
				targetWidgetUri = data.anchorUri,
				targetAnchorPoint = data.position.targetAnchorPoint,
				subjectAnchorPoint = data.position.subjectAnchorPoint,
				offset = data.position.offset,
			})
			return nil
		end, { v, data.anchorUri, data.position })
	end

	React.useEffect(function()
		return function()
			if ref.current then
				ref.current()
			end
		end
	end, {})

	return v
end

return usePanel