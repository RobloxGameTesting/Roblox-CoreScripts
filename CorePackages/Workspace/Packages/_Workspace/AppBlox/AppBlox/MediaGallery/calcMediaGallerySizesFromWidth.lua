local AppBlox = script:FindFirstAncestor("AppBlox")

local parent = AppBlox.Parent
local UIBlox = require(parent.UIBlox)
local ImageSet = UIBlox.App.ImageSet
local IconSize = ImageSet.Enum.IconSize
local getIconSize = ImageSet.getIconSize

local iconSize = getIconSize(IconSize.Medium)

function calcMediaGallerySizesFromWidth(xOffset: number, p: number, flag: boolean?)
	local xOffset2 = if flag then xOffset else xOffset - iconSize * 2
	local yOffset = math.floor(xOffset2 / (16 / 9))

	local xOffset3
	if flag then
		xOffset3 = math.floor((xOffset - (p - 1) * 12) / p)
	else
		xOffset3 = math.floor((xOffset - (p - 1) * 12 - iconSize * 2) / p)
	end

	local xOffset4 = if flag then xOffset + iconSize * 2 else xOffset
	local yOffset2 = math.floor(xOffset3 / (16 / 9))
	local yOffset3 = yOffset + yOffset2 + 24

	return {
		contentSize = UDim2.fromOffset(xOffset, yOffset3),
		previewSize = UDim2.fromOffset(xOffset2, yOffset),
		paginationSize = UDim2.fromOffset(xOffset4, yOffset2),
		thumbnailSize = UDim2.fromOffset(xOffset3, yOffset2),
	}
end

return calcMediaGallerySizesFromWidth