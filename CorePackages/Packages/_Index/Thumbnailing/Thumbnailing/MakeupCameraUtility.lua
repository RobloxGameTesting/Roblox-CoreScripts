local MakeupCameraUtility = {}

local function makeCameraCFrame(position: Vector3, vector3: Vector3): CFrame
	return CFrame.lookAt(position, position + vector3)
end

local cframe = CFrame.lookAt(Vector3.new(0, 0.0936213, -15.755899), Vector3.new(0, 0.0936213, -14.755899))
local cframes = {
	[76] = CFrame.lookAt(Vector3.new(4.5928926, 0.37917417, -7.374273), Vector3.new(4.0461125, 0.35952252, -6.537227)),

	[77] = CFrame.lookAt(Vector3.new(4.593966, 0.2791934, -7.375918), Vector3.new(4.047186, 0.25954175, -6.5388722)),

	[88] = cframe,
	[89] = CFrame.lookAt(Vector3.new(0, -0.2991416, -6.4134803), Vector3.new(0, -0.2991416, -5.4134803)),

	[90] = CFrame.lookAt(Vector3.new(0, 0.10852961, -9.357428), Vector3.new(0, 0.10852961, -8.357428)),
}

function MakeupCameraUtility.SetupCamera(state, focus: CFrame, key: number?)
	local cframe2 = if key then cframes[key] else nil
	state.CFrame = focus * (cframe2 or cframe)
	state.Focus = focus
	state.FieldOfView = 5
end

return MakeupCameraUtility