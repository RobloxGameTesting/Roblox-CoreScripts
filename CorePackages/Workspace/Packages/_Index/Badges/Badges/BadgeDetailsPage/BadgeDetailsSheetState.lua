local isBadgeDetailsSheetOpen = false

local function getIsBadgeDetailsSheetOpen()
	return isBadgeDetailsSheetOpen
end

local function setIsBadgeDetailsSheetOpen(isBadgeDetailsSheetOpen2: boolean)
	isBadgeDetailsSheetOpen = isBadgeDetailsSheetOpen2
end

return {
	getIsBadgeDetailsSheetOpen = getIsBadgeDetailsSheetOpen,
	setIsBadgeDetailsSheetOpen = setIsBadgeDetailsSheetOpen,
}