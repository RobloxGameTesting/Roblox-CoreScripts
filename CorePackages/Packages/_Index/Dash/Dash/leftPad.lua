-- 1 of 1 functions is the same as in Dash 3.3.1 (Roblox/dash, MIT) and takes its names from there

local function leftPad(input: string, length: number, prefix: string?): string
	local definedPrefix = prefix or " "

	local padLength = length - input:len()
	local remainder = padLength % definedPrefix:len()
	local repetitions = (padLength - remainder) / definedPrefix:len()
	return string.rep(definedPrefix or " ", repetitions) .. definedPrefix:sub(1, remainder) .. input
end

return leftPad