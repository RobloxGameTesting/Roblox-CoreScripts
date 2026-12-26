local function getModalWindowWidth(p: number): number
	return p < 540 and p or 540
end

return getModalWindowWidth