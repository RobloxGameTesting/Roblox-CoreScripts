local ViewRecyclerRoblox = script:FindFirstAncestor("ViewRecyclerRoblox")
local ViewRecycler = require(ViewRecyclerRoblox.Parent.ViewRecycler)

local ScrollbarOverlay = require(ViewRecyclerRoblox.RobloxAdapter.ScrollbarOverlay)

local AttachedViewportOverlay = {}

local function createFrame(name: string, parent) -- 3 equivalent calls inferred from this helper
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.Active = false
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Selectable = false
	frame.Parent = parent
	return frame
end

function AttachedViewportOverlay.new(props, p)
	local viewRecyclerOverlayContainer = Instance.new("Folder")
	viewRecyclerOverlayContainer.Name = "ViewRecyclerOverlayContainer"
	local frame = createFrame("ViewRecyclerOverlayBounds", viewRecyclerOverlayContainer) -- inferred equivalent call
	frame.Size = UDim2.fromScale(1, 1)
	local frame2 = createFrame("ViewRecyclerOverlayWindow", frame) -- inferred equivalent call
	local frame3 = createFrame("ViewRecyclerOverlay", frame2) -- inferred equivalent call
	frame3.ClipsDescendants = true
	local fn = ScrollbarOverlay.connect(props, frame3, p)
	local flag = false

	local function synchronize()
		if flag or viewRecyclerOverlayContainer.Parent == nil then
			return
		end
		frame2.Visible = props.Visible
		frame2.ZIndex = props.ZIndex + 1
		frame.ZIndex = frame2.ZIndex
		local absoluteSize = frame.AbsoluteSize
		if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
			return
		end
		local absoluteSize2 = props.AbsoluteSize
		local offset = props.AbsolutePosition - frame.AbsolutePosition
		frame2.Size = UDim2.fromScale(absoluteSize2.X / absoluteSize.X, absoluteSize2.Y / absoluteSize.Y)
		local offset2 = props.AbsolutePosition - frame2.AbsolutePosition
		if math.abs(offset2.X) >= 0.5 or math.abs(offset2.Y) >= 0.5 then
			frame2.Position = UDim2.fromScale(offset.X / absoluteSize.X, offset.Y / absoluteSize.Y)
		end
	end

	local function reparent() -- 1 equivalent call inferred from this helper
		if flag then
			return
		end
		viewRecyclerOverlayContainer.Parent = props.Parent
		synchronize()
	end

	local connections = {
		props:GetPropertyChangedSignal("AbsolutePosition"):Connect(synchronize),
		props:GetPropertyChangedSignal("AbsoluteSize"):Connect(synchronize),
		props:GetPropertyChangedSignal("Visible"):Connect(synchronize),
		props:GetPropertyChangedSignal("ZIndex"):Connect(synchronize),
		props:GetPropertyChangedSignal("Parent"):Connect(reparent),
		frame2:GetPropertyChangedSignal("AbsolutePosition"):Connect(synchronize),
		frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(synchronize),
	}
	reparent() -- inferred equivalent call

	return table.freeze({
		overlay = frame3,
		destroy = function()
			if flag then
				return
			end
			flag = true
			for _, connection in connections do
				connection:Disconnect()
			end
			fn()
			viewRecyclerOverlayContainer:Destroy()
		end,
	})
end

return AttachedViewportOverlay