local function findBackdrop(p): Instance?
	local layerCollector = p
	for _ = 1, 3 do
		if layerCollector == nil or layerCollector:IsA("LayerCollector") then
			return nil
		end
		local backdrop = layerCollector:FindFirstChild("Backdrop")
		if backdrop ~= nil and backdrop:IsA("GuiObject") then
			return backdrop
		end
		layerCollector = layerCollector.Parent
	end
	return nil
end

local function getSheetStructure(sheet)
	local scrollingFrame = sheet:FindFirstChildOfClass("ScrollingFrame")
	local sheetContainer = if scrollingFrame ~= nil then scrollingFrame:FindFirstChild("SheetContainer") else nil
	if scrollingFrame ~= nil and sheetContainer ~= nil and sheetContainer:IsA("GuiObject") then
		return {
			kind = "bottom",
			sheet = sheet,
			scroller = scrollingFrame,
			container = sheetContainer,
			backdrop = findBackdrop(scrollingFrame),
		}
	end

	return {
		kind = sheet.Position.X.Scale == 1 and "side" or "center",
		sheet = sheet,
		scroller = nil,
		container = nil,
		backdrop = findBackdrop(sheet.Parent),
	}
end

return getSheetStructure