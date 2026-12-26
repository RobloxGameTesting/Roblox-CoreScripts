local CoreGui = game:GetService("CoreGui")
local StarterGui = game:GetService("StarterGui")
local Package = script.Parent.Parent

local React = require(Package.React)
local ReactRoblox = require(Package.ReactRoblox)

local FFlagExpChatTextChannelWindowFixLayerCollectorGeometry = require(script.Parent.Flags.FFlagExpChatTextChannelWindowFixLayerCollectorGeometry)
local createLayerCollectorOverlay = require(script.Parent.createLayerCollectorOverlay)

local defineFastInt = game:DefineFastInt("ExpChatTextChannelWindowMinWidth", 200)
local defineFastInt2 = game:DefineFastInt("ExpChatTextChannelWindowMinHeight", 200)

local textChannelWindowSet = {}

local function getEffectiveAdornee(billboardGui) -- 2 equivalent calls inferred from this helper
	if billboardGui.Adornee ~= nil then
		return billboardGui.Adornee
	end
	local parent = billboardGui.Parent
	if parent and parent:IsA("BasePart") then
		return parent
	end
	return nil
end

local function createOverlay(textChannelWindow, instance)
	if instance and instance:IsA("SurfaceGui") then
		local surfaceGui = Instance.new("SurfaceGui")
		surfaceGui.Name = "TextChannelWindowOverlay_" .. textChannelWindow.Name
		surfaceGui.ResetOnSpawn = false
		surfaceGui.Adornee = getEffectiveAdornee(instance) -- inferred equivalent call
		surfaceGui.Face = instance.Face
		surfaceGui.SizingMode = instance.SizingMode
		surfaceGui.CanvasSize = instance.CanvasSize
		surfaceGui.Parent = CoreGui
		return surfaceGui
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "TextChannelWindowOverlay_" .. textChannelWindow.Name
	screenGui.ResetOnSpawn = false
	if instance and instance:IsA("ScreenGui") then
		screenGui.IgnoreGuiInset = instance.IgnoreGuiInset
		screenGui.DisplayOrder = -1
		screenGui.ZIndexBehavior = instance.ZIndexBehavior
	else
		screenGui.IgnoreGuiInset = true
		screenGui.DisplayOrder = -1
		screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	end
	screenGui.Parent = CoreGui
	return screenGui
end

local function connectGuiObjectSync(textChannelWindow, frame, _, connections)
	local function syncTransform()
		frame.Position = UDim2.fromOffset(textChannelWindow.AbsolutePosition.X, textChannelWindow.AbsolutePosition.Y)
		frame.Size = UDim2.fromOffset(textChannelWindow.AbsoluteSize.X, textChannelWindow.AbsoluteSize.Y)
		frame.Rotation = textChannelWindow.Rotation
	end

	table.insert(connections, textChannelWindow:GetPropertyChangedSignal("AbsolutePosition"):Connect(syncTransform))
	table.insert(connections, textChannelWindow:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncTransform))
	table.insert(connections, textChannelWindow:GetPropertyChangedSignal("Rotation"):Connect(syncTransform))
end

local function connectSurfaceGuiSync(scrollingFrame, state, connections)
	local function syncAdornee()
		state.Adornee = getEffectiveAdornee(scrollingFrame) -- inferred equivalent call
	end
	table.insert(connections, scrollingFrame:GetPropertyChangedSignal("Adornee"):Connect(syncAdornee))

	table.insert(connections, scrollingFrame:GetPropertyChangedSignal("Parent"):Connect(syncAdornee))
	table.insert(
		connections,
		scrollingFrame:GetPropertyChangedSignal("Face"):Connect(function()
			state.Face = scrollingFrame.Face
		end)
	)

	table.insert(
		connections,
		scrollingFrame:GetPropertyChangedSignal("SizingMode"):Connect(function()
			state.SizingMode = scrollingFrame.SizingMode
		end)
	)

	table.insert(
		connections,
		scrollingFrame:GetPropertyChangedSignal("CanvasSize"):Connect(function()
			state.CanvasSize = scrollingFrame.CanvasSize
		end)
	)
end

local function connectScreenGuiSync(instance, state, connections)
	table.insert(
		connections,
		instance:GetPropertyChangedSignal("IgnoreGuiInset"):Connect(function()
			state.IgnoreGuiInset = instance.IgnoreGuiInset
		end)
	)

	table.insert(
		connections,
		instance:GetPropertyChangedSignal("ZIndexBehavior"):Connect(function()
			state.ZIndexBehavior = instance.ZIndexBehavior
		end)
	)
end

local function connectLayerCollectorSync(instance, instance2, connections) -- 1 equivalent call inferred from this helper
	if instance == nil then
		return
	end
	if instance:IsA("SurfaceGui") then
		connectSurfaceGuiSync(instance, instance2, connections)
	elseif instance:IsA("ScreenGui") then
		connectScreenGuiSync(instance, instance2, connections)
	end
end

local function doMount(textChannelWindow, p)
	if not textChannelWindow:IsA("TextChannelWindow") then
		return nil
	end

	if textChannelWindowSet[textChannelWindow] then
		return nil
	end

	local layerCollector = textChannelWindow:FindFirstAncestorWhichIsA("LayerCollector")
	if layerCollector and not layerCollector:IsA("ScreenGui") and not layerCollector:IsA("SurfaceGui") then
		return nil
	end

	local instance = if FFlagExpChatTextChannelWindowFixLayerCollectorGeometry
		then createLayerCollectorOverlay.create(textChannelWindow, layerCollector)
		else createOverlay(textChannelWindow, layerCollector)

	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.Position = UDim2.fromOffset(textChannelWindow.AbsolutePosition.X, textChannelWindow.AbsolutePosition.Y)
	frame.Size = UDim2.fromOffset(textChannelWindow.AbsoluteSize.X, textChannelWindow.AbsoluteSize.Y)
	frame.Rotation = textChannelWindow.Rotation
	frame.Parent = instance

	local root = ReactRoblox.createRoot(frame)
	root:render(p)

	local connections = {}

	connectGuiObjectSync(textChannelWindow, frame, instance, connections)
	if FFlagExpChatTextChannelWindowFixLayerCollectorGeometry then
		createLayerCollectorOverlay.connect(layerCollector, instance, connections)
	else
		connectLayerCollectorSync(layerCollector, instance, connections) -- inferred equivalent call
	end

	local function updateEnabled() -- 1 equivalent call inferred from this helper
		instance.Enabled = textChannelWindow.IsRendering
			and textChannelWindow.AbsoluteSize.X >= defineFastInt
			and textChannelWindow.AbsoluteSize.Y >= defineFastInt2
	end
	updateEnabled() -- inferred equivalent call
	table.insert(connections, textChannelWindow:GetPropertyChangedSignal("IsRendering"):Connect(updateEnabled))
	table.insert(connections, textChannelWindow:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateEnabled))

	local function unmount()
		for _, connection in connections do
			connection:Disconnect()
		end
		root:unmount()
		instance:Destroy()
		textChannelWindowSet[textChannelWindow] = nil
	end

	table.insert(connections, textChannelWindow.Destroying:Connect(unmount))

	textChannelWindowSet[textChannelWindow] = true
	return unmount
end

local function mountToTargetInstance(instance, p)
	if instance:IsDescendantOf(StarterGui) then
		return nil
	end

	return doMount(instance, p)
end

return mountToTargetInstance