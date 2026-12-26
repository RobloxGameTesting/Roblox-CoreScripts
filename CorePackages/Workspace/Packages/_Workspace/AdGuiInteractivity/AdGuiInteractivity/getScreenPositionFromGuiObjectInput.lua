local AdGuiInteractivity = script:FindFirstAncestor("AdGuiInteractivity")

local guiPositionToScreenPosition = require(AdGuiInteractivity.guiPositionToScreenPosition)

return function(instance, p)
	local currentCamera = game.Workspace.CurrentCamera
	if not currentCamera then
		return Vector2.zero
	end

	local layerCollector = instance:FindFirstAncestorWhichIsA("LayerCollector")
	local halfViewportSize = currentCamera.ViewportSize / 2
	if not layerCollector then
		return halfViewportSize
	end

	local vector2 = Vector2.new(p.Position.X, p.Position.Y)
	if vector2 == Vector2.zero then
		vector2 = instance.AbsolutePosition + instance.AbsoluteSize / 2
	end

	return guiPositionToScreenPosition(layerCollector, vector2, currentCamera) or halfViewportSize
end