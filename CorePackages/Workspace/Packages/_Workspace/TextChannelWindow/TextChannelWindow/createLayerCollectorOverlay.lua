local CoreGui = game:GetService("CoreGui")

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

local function create(p, instance)
	if instance and instance:IsA("SurfaceGui") then
		local surfaceGui = Instance.new("SurfaceGui")
		surfaceGui.Name = "TextChannelWindowOverlay_" .. p.Name
		surfaceGui.ResetOnSpawn = false
		surfaceGui.Adornee = getEffectiveAdornee(instance) -- inferred equivalent call
		surfaceGui.Face = instance.Face
		surfaceGui.SizingMode = instance.SizingMode
		surfaceGui.CanvasSize = instance.CanvasSize

		surfaceGui.PixelsPerStud = instance.PixelsPerStud
		surfaceGui.Parent = CoreGui
		return surfaceGui
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "TextChannelWindowOverlay_" .. p.Name
	screenGui.ResetOnSpawn = false
	if instance and instance:IsA("ScreenGui") then
		screenGui.IgnoreGuiInset = false
		screenGui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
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

local function connectSurfaceGuiSync(scrollingFrame, state, list)
	local function syncAdornee()
		state.Adornee = getEffectiveAdornee(scrollingFrame) -- inferred equivalent call
	end
	table.insert(list, scrollingFrame:GetPropertyChangedSignal("Adornee"):Connect(syncAdornee))

	table.insert(list, scrollingFrame:GetPropertyChangedSignal("Parent"):Connect(syncAdornee))
	table.insert(
		list,
		scrollingFrame:GetPropertyChangedSignal("Face"):Connect(function()
			state.Face = scrollingFrame.Face
		end)
	)

	table.insert(
		list,
		scrollingFrame:GetPropertyChangedSignal("SizingMode"):Connect(function()
			state.SizingMode = scrollingFrame.SizingMode

			state.CanvasSize = scrollingFrame.CanvasSize
			state.PixelsPerStud = scrollingFrame.PixelsPerStud
		end)
	)

	table.insert(
		list,
		scrollingFrame:GetPropertyChangedSignal("CanvasSize"):Connect(function()
			state.CanvasSize = scrollingFrame.CanvasSize
		end)
	)

	table.insert(
		list,
		scrollingFrame:GetPropertyChangedSignal("PixelsPerStud"):Connect(function()
			state.PixelsPerStud = scrollingFrame.PixelsPerStud
		end)
	)
end

local function connectScreenGuiSync(instance, state, list) -- 1 equivalent call inferred from this helper
	table.insert(
		list,
		instance:GetPropertyChangedSignal("ZIndexBehavior"):Connect(function()
			state.ZIndexBehavior = instance.ZIndexBehavior
		end)
	)
end

local function connect(instance, state, list)
	if instance == nil then
		return
	end
	if instance:IsA("SurfaceGui") then
		connectSurfaceGuiSync(instance, state, list)
	elseif instance:IsA("ScreenGui") then
		connectScreenGuiSync(instance, state, list) -- inferred equivalent call
	end
end

return {
	create = create,
	connect = connect,
}