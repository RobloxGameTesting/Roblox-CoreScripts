local function shouldShowSystemScrim(flag: boolean, flag2: boolean, flag3: boolean): boolean
	return flag or flag2 or flag3
end

local function getScrimTapAction(flag: boolean, flag2: boolean, flag3: boolean): string
	if flag then
		return "Resume"
	end
	if flag2 then
		return "CloseSideSheet"
	end
	if flag3 then
		return "CloseStandaloneChat"
	end
	return "Ignore"
end

return {
	shouldShowSystemScrim = shouldShowSystemScrim,
	getScrimTapAction = getScrimTapAction,
}