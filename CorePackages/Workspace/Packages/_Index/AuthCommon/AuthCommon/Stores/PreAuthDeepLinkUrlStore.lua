local url

local PreAuthDeepLinkUrlStore = {}

function PreAuthDeepLinkUrlStore.getUrl()
	return url
end

function PreAuthDeepLinkUrlStore.setUrl(url2: string?)
	url = url2
end

return PreAuthDeepLinkUrlStore