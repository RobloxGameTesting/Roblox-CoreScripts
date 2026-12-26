local Regex = require(script.Parent.Regex)

local one = Regex.oneOf({ Regex.set("\\w\\-\\.\\_\\~\\!\\$\\&\\'\\*\\+\\,\\;\\=\\(\\)\\:\\@"), "\\%[A-Fa-f0-9]{2}" })
local one2 = Regex.oneOf({
	Regex.set("\\w\\-\\.\\_\\~\\!\\$\\&\\'\\*\\+\\,\\;\\=\\(\\)\\:\\@\\/\\?"),
	"\\%[A-Fa-f0-9]{2}",
})
local one3 = Regex.oneOf({
	Regex.set("\\w\\-\\.\\_\\~\\!\\$\\&\\'\\*\\+\\,\\;\\=\\(\\)\\:\\@\\/\\?\\#"),
	"\\%[A-Fa-f0-9]{2}",
})

local list = { "https", "http" }

local list2 = {
	"com",
	"net",
	"org",
	"[a-z]{2}",
}

local text = "\\w(?:[\\w\\-]{0,61}\\w)?" .. Regex.DOT .. Regex.zeroOrMore(Regex.oneOf(list2) .. Regex.DOT)
	.. Regex.oneOf(list2)

return {
	PATH_CHAR = one,
	QUERY_CHAR = one2,
	FRAGMENT_CHAR = one3,
	ANY_DOMAIN_NAME = "\\w(?:[\\w\\-]{0,61}\\w)?",

	ANY_HOSTNAME_PATTERN = text,
	HTTP_PROTOCOL_PATTERNS = list,
	COMMON_TLD_PATTERNS = list2,
	ANY_DOMAIN_PATTERN = text,
}