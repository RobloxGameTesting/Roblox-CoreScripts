local types = require(script.Parent.types)

local function hasRating(p): boolean
	return p.reasons ~= nil and table.find(p.reasons, "content_rating") ~= nil
end

local function showsDot(item, flag: boolean, flag2: boolean): boolean -- 1 equivalent call inferred from this helper
	local reasons = item.reasons
	if reasons == nil then
		return not flag
	end
	for _, reason in reasons do
		if reason == "content_rating" then
			if flag2 then
				return true
			end
		elseif not flag then
			return true
		end
	end
	return false
end

local function anyShowsDot(items, universeId: string?, flag: boolean): boolean
	for _, item in items do
		if showsDot(item, item.universeId == universeId, flag) then -- inferred equivalent call
			return true
		end
	end
	return false
end

local function hasReasons(p): boolean
	return p ~= nil and p.reasonsVersion ~= nil and p.reasonsVersion >= 1
end

return {
	hasReasons = hasReasons,
	hasRating = hasRating,
	showsDot = showsDot,
	anyShowsDot = anyShowsDot,
}