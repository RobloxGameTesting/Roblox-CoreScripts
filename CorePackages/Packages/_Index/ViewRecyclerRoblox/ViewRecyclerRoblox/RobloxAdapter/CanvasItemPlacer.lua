local FFlagViewRecyclerReact084 = require(script:FindFirstAncestor("ViewRecyclerRoblox").Flags).FFlagViewRecyclerReact084
local ViewRecyclerRoblox = script:FindFirstAncestor("ViewRecyclerRoblox")
local ViewRecycler = require(ViewRecyclerRoblox.Parent.ViewRecycler)

local SlotGeometry = require(ViewRecyclerRoblox.RobloxAdapter.SlotGeometry)

local CanvasItemPlacer = {}

function CanvasItemPlacer.createState()
	return {
		unpinnedZIndex = nil,
		parent = nil,
		anchorPointInitialized = false,
		position = nil,
		size = nil,
		automaticSize = nil,
		visible = nil,
		zIndex = nil,
	}
end

local function resetAppliedState(state) -- 3 equivalent calls inferred from this helper
	state.anchorPointInitialized = false
	state.position = nil
	state.size = nil
	state.automaticSize = nil
	state.visible = nil
	state.zIndex = nil
end

function CanvasItemPlacer.getGeometry(p, data, key, flag: boolean, p2: number, options)
	if data.mainAxisOffset ~= nil then
		p = {
			startOffset = data.mainAxisOffset,
			length = data.mainAxisLength or p.length,
		}
		p2 = 0
	end
	local position, size = SlotGeometry.get(p, key, flag, p2)
	local geometry = options or {}
	geometry.position = position
	geometry.size = size
	geometry.automaticSize = SlotGeometry.getAutomaticSize(key, flag)
	geometry.zIndexOffset = data.zIndex
	return geometry
end

function CanvasItemPlacer.place(props, parent, data, state, visible: boolean)
	local count = 0
	if props.Parent ~= parent or state.parent ~= parent then
		if props.Parent ~= parent then
			props.Parent = parent
			count += 1
		end
		state.parent = parent
		resetAppliedState(state) -- inferred equivalent call
	end
	if not state.anchorPointInitialized then
		props.AnchorPoint = Vector2.zero
		state.anchorPointInitialized = true
		count += 1
	end
	if state.position ~= data.position then
		props.Position = data.position
		state.position = data.position
		count += 1
	end
	if state.size ~= data.size then
		props.Size = data.size
		state.size = data.size
		count += 1
	end
	if state.automaticSize ~= data.automaticSize then
		props.AutomaticSize = data.automaticSize
		state.automaticSize = data.automaticSize
		count += 1
	end
	if state.visible ~= visible then
		props.Visible = visible
		state.visible = visible
		count += 1
	end

	local zIndex
	local zIndexOffset = data.zIndexOffset
	if zIndexOffset ~= nil then
		if state.unpinnedZIndex == nil then
			state.unpinnedZIndex = props.ZIndex
		end
		zIndex = state.unpinnedZIndex + zIndexOffset
	elseif state.unpinnedZIndex ~= nil then
		zIndex = state.unpinnedZIndex
		state.unpinnedZIndex = nil
	end
	if zIndex ~= nil and state.zIndex ~= zIndex then
		props.ZIndex = zIndex
		state.zIndex = zIndex
		count += 1
	elseif zIndex == nil then
		state.zIndex = props.ZIndex
	end
	return count
end

function CanvasItemPlacer.updatePosition(p, p2, p3): boolean
	if p3.position == p2.position then
		return false
	end
	p.Position = p2.position
	p3.position = p2.position
	return true
end

function CanvasItemPlacer.hide(guiObject, p)
	if p.visible ~= false then
		guiObject.Visible = false
		p.visible = false
	end
end

if FFlagViewRecyclerReact084 then
	function CanvasItemPlacer.release(guiObject, state)
		local count = 0
		if state.unpinnedZIndex ~= nil then
			if guiObject.ZIndex ~= state.unpinnedZIndex then
				guiObject.ZIndex = state.unpinnedZIndex
				count += 1
			end
			state.unpinnedZIndex = nil
		end
		if guiObject.Visible then
			guiObject.Visible = false
			count += 1
		end
		state.parent = nil
		resetAppliedState(state) -- inferred equivalent call
		return count
	end
end

function CanvasItemPlacer.detach(guiObject, state)
	local result

	if FFlagViewRecyclerReact084 then
		result = CanvasItemPlacer.release(guiObject, state)
	else
		result = 0
		if state.unpinnedZIndex ~= nil then
			if guiObject.ZIndex ~= state.unpinnedZIndex then
				guiObject.ZIndex = state.unpinnedZIndex
				result += 1
			end
			state.unpinnedZIndex = nil
		end
		if guiObject.Visible then
			guiObject.Visible = false
			result += 1
		end
	end
	if guiObject.Parent ~= nil then
		guiObject.Parent = nil
		result += 1
	end

	if not FFlagViewRecyclerReact084 then
		state.parent = nil
		resetAppliedState(state) -- inferred equivalent call
	end
	return result
end

if not FFlagViewRecyclerReact084 then
	function CanvasItemPlacer.detachForTransfer(guiObject, state)
		local result = CanvasItemPlacer.detach(guiObject, state)
		if guiObject.Position ~= UDim2.new() then
			guiObject.Position = UDim2.new()
			result += 1
		end
		if guiObject.Size ~= UDim2.new() then
			guiObject.Size = UDim2.new()
			result += 1
		end
		if guiObject.AutomaticSize ~= Enum.AutomaticSize.None then
			guiObject.AutomaticSize = Enum.AutomaticSize.None
			result += 1
		end
		return result
	end
end

return CanvasItemPlacer