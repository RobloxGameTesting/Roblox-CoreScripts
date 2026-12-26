-- 2 of 2 functions are the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and take their names from there

local uniqueBaseId = "id-" .. tostring(math.random(100_000, 1_000_000))
local uuidCount = 0

local KeyGenerator = {}

function KeyGenerator._TESTING_ONLY_normalize_keys()
	uniqueBaseId = "id-"
	uuidCount = 0
end

function KeyGenerator.generateKey()
	local key = uniqueBaseId .. tostring(uuidCount)
	uuidCount += 1
	return key
end

return KeyGenerator