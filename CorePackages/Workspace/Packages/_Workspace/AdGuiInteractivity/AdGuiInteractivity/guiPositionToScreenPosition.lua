local GuiService = game:GetService("GuiService")

local cframes = {
	[Enum.NormalId.Front] = CFrame.identity,
	[Enum.NormalId.Left] = CFrame.fromEulerAngles(0, math.rad(90), 0),
	[Enum.NormalId.Back] = CFrame.fromEulerAngles(0, math.pi, 0),
	[Enum.NormalId.Right] = CFrame.fromEulerAngles(0, math.rad(-90), 0),
	[Enum.NormalId.Top] = CFrame.fromEulerAnglesYXZ(math.rad(90), math.rad(-90), 0),
	[Enum.NormalId.Bottom] = CFrame.fromEulerAnglesYXZ(math.rad(-90), math.rad(-90), 0),
}

local function guiPositionToScreenPosition(instance, vector2: Vector2, object: Camera)
	local vector = vector2 / instance.AbsoluteSize
	if instance:IsA("ScreenGui") then
		return vector2
	elseif instance:IsA("BillboardGui") then
		local screenSpaceBounds = instance:GetScreenSpaceBounds()
		if not screenSpaceBounds then
			return nil
		end

		return screenSpaceBounds.Min
			+ vector * Vector2.new(screenSpaceBounds.Width, screenSpaceBounds.Height)
			+ GuiService:GetInsetArea(Enum.ScreenInsets.None).Min
	elseif instance:IsA("SurfaceGui") then
		local adornee = instance.Adornee or instance.Parent
		if not adornee or not adornee:IsA("BasePart") then
			return nil
		end

		local cframe = cframes[instance.Face]

		local cframe2 = adornee.CFrame * cframe

		local abs = (cframe:Inverse() * adornee.Size):Abs()

		local worldPoint = cframe2 * (abs * Vector3.new(0.5 - vector.X, 0.5 - vector.Y, -0.5))

		local screenPoint, onScreen = object:WorldToScreenPoint(worldPoint)
		if not onScreen then
			return nil
		end

		return Vector2.new(screenPoint.X, screenPoint.Y)
	end

	return nil
end

return guiPositionToScreenPosition