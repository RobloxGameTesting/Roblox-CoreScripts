local Utility = {}

function Utility.sanitizeRichText(text: string)
	return string.gsub(
		string.gsub(string.gsub(string.gsub(string.gsub(text, "&", "&amp;"), "<", "&lt;"), ">", "&gt;"), '"', "&quot;"),
		"'",
		"&apos;"
	)
end

function Utility.convertTabsToSpaces(text: string)
	return string.gsub(text, "\t", "    ")
end

function Utility.removeControlChars(text: string)
	return string.gsub(text, "[\0\1\2\3\4\5\6\7\8\11\f\r\14\15\16\17\18\19\20\21\22\23\24\25\26\27\28\29\30\31]+", "")
end

return Utility