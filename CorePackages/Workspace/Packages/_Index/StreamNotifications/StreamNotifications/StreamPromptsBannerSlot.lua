local function EmptyBanner()
	return nil
end

local v = EmptyBanner

local StreamPromptsBannerSlot = {}

function StreamPromptsBannerSlot.set(value)
	v = value or EmptyBanner
end
function StreamPromptsBannerSlot.get()
	return v
end

return StreamPromptsBannerSlot