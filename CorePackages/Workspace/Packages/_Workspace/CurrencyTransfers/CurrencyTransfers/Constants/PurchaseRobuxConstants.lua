local ContentProvider = game:GetService("ContentProvider")

local function getPurchaseRobuxUrl()
	local text = string.gsub(ContentProvider.BaseUrl:lower(), "/m.", "/www.")
	text = string.gsub(text, "http:", "https:")
	return text .. "upgrades/robux?ctx=navpopover"
end

return {
	getPurchaseRobuxUrl = getPurchaseRobuxUrl,
	PURCHASE_ROBUX_WEBVIEW_TITLE = "Buy Robux",
}