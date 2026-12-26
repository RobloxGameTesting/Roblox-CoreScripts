local function uiScale(p)
	local v = 1
	local layerCollector = p
	while layerCollector ~= nil and not layerCollector:IsA("LayerCollector") do
		local layerCollectorUiScale = layerCollector:FindFirstChildWhichIsA("UIScale")
		if layerCollectorUiScale ~= nil then
			v *= layerCollectorUiScale.Scale
		end
		layerCollector = layerCollector.Parent
	end
	return v
end

return uiScale