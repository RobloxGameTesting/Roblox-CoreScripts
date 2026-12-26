local SheetShimTypes = require(script.Parent.SheetShimTypes)
local getSheetStructure = require(script.Parent.getSheetStructure)

local function readSheetContentInsets(data)
	local sheet = data.sheet
	local scroller = data.scroller
	local container = data.container
	if scroller ~= nil and container ~= nil then
		local sum = scroller.CanvasSize.Y.Offset + container.Position.Y.Offset
		local parent = sheet.Parent
		local y
		if parent ~= nil and parent:IsA("GuiBase2d") then
			y = parent.AbsoluteSize.Y
		else
			y = sheet.AbsoluteSize.Y
		end
		return {
			bottom = math.clamp(scroller.CanvasPosition.Y - sum, 0, y),
			right = 0,
		}
	end
	if data.kind == "side" then
		return {
			bottom = 0,
			right = math.clamp(-sheet.Position.X.Offset, 0, sheet.Size.X.Offset),
		}
	end
	return { bottom = 0, right = 0 }
end

return readSheetContentInsets