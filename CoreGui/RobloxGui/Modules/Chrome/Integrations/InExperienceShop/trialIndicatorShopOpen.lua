local flag = false

local function beginOutsideTrialIndicator()
	flag = true
end

local function finishOutsideTrialIndicator()
	flag = false
end

local function isOutsideTrialIndicator()
	return flag
end

return {
	beginOutsideTrialIndicator = beginOutsideTrialIndicator,
	finishOutsideTrialIndicator = finishOutsideTrialIndicator,
	isOutsideTrialIndicator = isOutsideTrialIndicator,
}