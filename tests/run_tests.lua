-- Host tests for netzkino.lua. Run them with luajit, which speaks the Lua
-- dialect of the box:
--
--   luajit tests/run_tests.lua [path/to/netzkino.lua]
--
-- The plugin is loaded into stubs of the Neutrino Lua API. The download
-- command it builds runs in a real shell, where a stand-in for curl writes
-- its arguments down and ends the way the test asks for.

local plugin = arg[1] or "plugin/netzkino.lua"

local count, failures = 0, 0
local function check(name, ok, detail)
	count = count + 1
	if ok then
		print("ok   " .. name)
	else
		failures = failures + 1
		print("FAIL " .. name .. (detail and (": " .. tostring(detail)) or ""))
	end
end
local function equal(name, got, want)
	check(name, got == want, string.format("got %q, want %q", tostring(got), tostring(want)))
end

local real_execute, real_remove = os.execute, os.remove

-- a directory of its own for all files of the run
local pipe = assert(io.popen("mktemp -d"))
local tmp = pipe:read("*l")
pipe:close()
assert(tmp and tmp:match("^/"), "no temporary directory")

local function write(path, text)
	local f = assert(io.open(path, "wb"))
	f:write(text)
	f:close()
end
local function read(path)
	local f = io.open(path, "rb")
	if f == nil then
		return nil
	end
	local text = f:read("*a")
	f:close()
	return text
end

real_execute("mkdir " .. tmp .. "/bin " .. tmp .. "/config " .. tmp .. "/films")
write(tmp .. "/bin/curl", [[
#!/bin/sh
for a in "$@"; do printf '%s\n' "$a"; done >> "$CALLS"
echo "--" >> "$CALLS"
case "$*" in
*/control/message*) exit 0 ;;
esac
if [ "$RESULT" = wait ]; then
	i=0; until [ -e "$CALLS.end" ] || [ $i = 200 ]; do sleep 0.05; i=$((i + 1)); done
	RESULT=0
fi
printf '%s' "$CODE"
exit "$RESULT"
]])
real_execute("chmod +x " .. tmp .. "/bin/curl")

-- the Neutrino API
CURL = {OK = 0}
DIR = {CONFIGDIR = tmp .. "/config"}
FONT = {MENU = 1}
MENU_RETURN = {EXIT = 1, EXIT_ALL = 2}
RC = setmetatable({}, {__index = function(_, key) return key end})

-- the answers of the film server, and what the plugin asked for
local answer
local asked = {}
curl = {new = function()
	return {
		download = function(_, t)
			asked[#asked + 1] = t.url
			local text = answer(t.url)
			if text == nil then
				return 1
			end
			return CURL.OK, text
		end,
		encodeUri = function(_, text)
			return (text:gsub("[^A-Za-z0-9%-%._~]", function(c)
				return string.format("%%%02X", c:byte())
			end))
		end,
	}
end}

-- the lists: a text stands for the table stored under it
local lists = {}
package.preload["json"] = function()
	return {decode = function(_, text)
		if text == "" then
			return nil
		end
		assert(lists[text] ~= nil, "no JSON")
		return lists[text]
	end}
end

local settings = {}
configfile = {new = function()
	local values = {}
	return {
		loadConfig = function(_, path) values = settings[path:match("[^/]*$")] or {} end,
		getString = function(_, key, default) return values[key] or default end,
		getInt32 = function(_, key, default) return values[key] or default end,
	}
end}

local shown = {}
messagebox = {exec = function(t) shown[#shown + 1] = t.text end}
hintbox = {new = function(t)
	shown[#shown + 1] = t.text
	return {paint = function() end, hide = function() end}
end}
local menus = {}
-- the rows to pick, one for each menu that opens; with none left a menu is
-- closed without a choice
local picks = {}
menu = {new = function(t)
	local m, rows = {title = t.name, items = {}}, {}
	menus[#menus + 1] = m
	return {
		addKey = function() end,
		addItem = function(_, item)
			m.items[#m.items + 1] = item.name
			rows[item.name or ""] = item
		end,
		exec = function()
			local row = rows[table.remove(picks, 1)]
			if row then
				_G[row.action](row.id)
			end
		end,
	}
end}
neutrino = function()
	return {
		FontHeight = function() return 30 end,
		GetInput = function() return RC.ok, 0 end,
	}
end

-- commands of the plugin are kept, not run
local commands = {}
os.execute = function(command) commands[#commands + 1] = command end
os.tmpname = function() return tmp .. "/icon" end
local real_print = print
local function quiet(f, ...)
	print = function() end
	local ok, err = pcall(f, ...)
	print = real_print
	return ok, err
end

-- The plugin runs its main part when it is loaded.
local function start()
	shown, menus, asked = {}, {}, {}
	return quiet(function() assert(loadfile(plugin))() end)
end

local function has(list, text)
	for _, entry in ipairs(list) do
		if entry and entry:find(text, 1, true) then
			return true
		end
	end
	return false
end

-- asks the plugin for a film; the command for it is kept in commands
local function ask(title, stream)
	movies = {{title = title, stream = stream}}
	commands, shown = {}, {}
	return quiet(download_stream, 1)
end

-- the shell command that runs the commands of the plugin
local function runner(code, result)
	write(tmp .. "/command", table.concat(commands, "\n") .. "\nwait\n")
	write(tmp .. "/calls", "")
	return string.format("PATH=%s/bin:$PATH CALLS=%s/calls CODE=%s RESULT=%s sh %s/command > %s/output 2>&1",
		tmp, tmp, code, result, tmp, tmp)
end

-- starts a download and runs its command; returns the calls of curl, each
-- with its arguments, and what the command printed
local function download(title, stream, code, result)
	local ok, err = ask(title, stream)
	if not ok then
		return {}, err
	end
	real_execute(runner(code or "200", result or "0"))
	local calls = {}
	for block in read(tmp .. "/calls"):gmatch("(.-)%-%-\n") do
		local args = {}
		for line in block:gmatch("([^\n]*)\n") do
			args[#args + 1] = line
			args[line] = #args
		end
		calls[#calls + 1] = args
	end
	return calls, read(tmp .. "/output")
end
local function target(call)
	return call[call["-o"] + 1]
end

-- no answer of the server: the script says so and reaches its end
answer = function() return nil end
local ok, err = start()
check("without a network the plugin ends without a Lua error", ok, err)
check("without a network it says that the categories did not load",
	has(shown, "Die Kategorien konnten nicht geladen werden."))
check("the list is asked for over https", asked[1] and asked[1]:find("^https://") ~= nil, asked[1])

-- answers that hold no list
lists["error object"] = {status = "error"}
lists["number"] = 42
for _, text in ipairs({"", "<html>an error page</html>", "error object", "number"}) do
	answer = function() return text end
	ok, err = start()
	check(string.format("%q instead of the categories gives the message", text),
		ok and has(shown, "Die Kategorien konnten nicht geladen werden."), err)
	shown = {}
	categories = {{category_id = 1, title = "Alle"}}
	ok, err = quiet(get_movies, 1)
	check(string.format("%q instead of the films gives the message", text),
		ok and has(shown, "Die Filme konnten nicht geladen werden."), err)
end

-- a list
lists["categories"] = {categories = {{id = 1, title = "Highlights", post_count = 2}}}
lists["films"] = {pages = 1, posts = {
	{title = "Film Eins", content = "", custom_fields = {Streaming = {"Ordner/Film_Eins"}}},
	{title = "Film ohne Stream", content = ""},
}}
answer = function(url) return url:find("index.json", 1, true) and "categories" or "films" end
ok, err = start()
check("the categories come as a menu", ok and menus[1] and has(menus[1].items, "Highlights"), err)
ok, err = quiet(get_movies, 1)
check("the films come as a menu", ok and has(menus[2].items, "Film Eins"), err)
check("a film without a stream is left out", not has(menus[2].items, "Film ohne Stream"))

-- the server counts the pages of a category from 0, the menu from 1
local first, second = "Film der ersten Seite", "Film der zweiten Seite"
for nr, title in ipairs({first, second}) do
	lists["page=" .. nr - 1] = {pages = 2, posts = {{title = title, content = "", custom_fields = {Streaming = {"Film"}}}}}
end
lists["page=2"] = {pages = 2, posts = {}}
answer = function(url) return url:match("page=%d+") or "categories" end
picks = {"Highlights", "Nächste Seite", "Vorherige Seite"}
ok, err = start()
for i, want in ipairs({
	{"a category opens with its first page", "Seite 1 von 2", first},
	{"the next page follows", "Seite 2 von 2", second},
	{"the previous page comes back", "Seite 1 von 2", first},
}) do
	local items = menus[i + 1] and menus[i + 1].items or {}
	check(want[1], ok and has(items, want[2]) and has(items, want[3]), err or table.concat(items, ", "))
end

-- the names of the files
local films = tmp .. "/films"
settings["neutrino.conf"] = {network_nfs_recordingdir = films}
for _, case in ipairs({
	{"a normal title keeps its name", "Nosferatu: Eine Symphonie (1922)", "Nosferatu: Eine Symphonie (1922)"},
	{"an apostrophe stays in the name", "Charlie's Farm", "Charlie's Farm"},
	{"two apostrophes stay in the name", "Rock 'n' Roll", "Rock 'n' Roll"},
	{"a slash becomes a hyphen", "Fremde Verwandte Teil 1/ 2", "Fremde Verwandte Teil 1- 2"},
	{"a line break becomes a space", "Erste Zeile\nZweite Zeile", "Erste Zeile Zweite Zeile"},
	{"umlauts and dashes stay in the name", "Bad Samaritan – Im Visier der Täter", "Bad Samaritan – Im Visier der Täter"},
}) do
	local calls = download(case[2], "Ordner/Film")
	equal(case[1], calls[1] and target(calls[1]), films .. "/" .. case[3] .. ".mp4")
end

-- the addresses
local server = "https://pmd.netzkino-seite.netzkino.de/"
for _, case in ipairs({
	{"a plain path stays as it is", "Ordner/Film_Eins_3000000", "Ordner/Film_Eins_3000000.mp4"},
	{"a space in the path is encoded", "Great Movies/Film", "Great%20Movies/Film.mp4"},
	{"an en dash in the path is encoded", "Atlas_Film/Film_–_Zwei", "Atlas_Film/Film_%E2%80%93_Zwei.mp4"},
}) do
	local calls = download("Film", case[2])
	equal(case[1], calls[1] and calls[1][#calls[1]], server .. case[3])
end

-- the command
local calls, output = download("Film", "Ordner/Film")
check("curl resumes, follows a redirect and saves no error page",
	calls[1]["--fail"] and calls[1]["-L"] and calls[1]["-C"] and calls[1][calls[1]["-C"] + 1] == "-")
equal("a download that worked gives no message", #calls, 1)
equal("a download that worked prints no line", output, "")

calls, output = download("Charlie's Farm", "Ordner/Fehlt", "403", 22)
equal("a refused download gives one message", #calls, 2)
equal("the message names the film", calls[2] and calls[2][#calls[2]],
	"http://127.0.0.1:80/control/message?popup=Download%20fehlgeschlagen%3A%20Charlie%27s%20Farm")
equal("a refused download prints a line", output, "Error while downloading " .. server .. "Ordner/Fehlt.mp4\n")
equal("no connection gives a message", #download("Film", "Ordner/Film", "000", 7), 2)
equal("a film that is there already gives no message", #download("Film", "Ordner/Film", "416", 22), 1)

settings["nhttpd.conf"] = {["WebsiteMain.port"] = 8080}
calls = download("Film", "Ordner/Fehlt", "403", 22)
check("the message goes to the port of the web server",
	calls[2] and calls[2][#calls[2]]:find("^http://127%.0%.0%.1:8080/") ~= nil, calls[2] and calls[2][#calls[2]])

-- files that are there already
write(films .. "/Seite.mp4", '<?xml version="1.0"?><Error/>')
download("Seite", "Ordner/Seite")
check("a saved error page is removed before the download", read(films .. "/Seite.mp4") == nil)
write(films .. "/Halb.mp4", "\0\0\0\32ftypisom")
download("Halb", "Ordner/Halb")
equal("a part of a film stays for resuming", read(films .. "/Halb.mp4"), "\0\0\0\32ftypisom")

-- a film that is loading already: the stand-in for curl waits for a file
local function wait_for(path)
	real_execute("i=0; until [ -s " .. path .. " ] || [ $i = 100 ]; do sleep 0.05; i=$((i + 1)); done")
end
ask("Charlie's Farm", "Ordner/Film")
real_execute("{ " .. runner("200", "wait") .. "; echo > " .. tmp .. "/done; } &")
wait_for(tmp .. "/calls")
ok, err = ask("Charlie's Farm", "Ordner/Film")
equal("a film that is loading is not loaded a second time", ok and #commands or err, 0)
check("a hint says that it is loading", has(shown, "Wird schon geladen: Charlie's Farm"), shown[1])
ok, err = ask("Charlie's Farm 2", "Ordner/Film_2")
equal("another film can load beside it", ok and #commands or err, 1)
write(tmp .. "/calls.end", "")
wait_for(tmp .. "/done")
ok, err = ask("Charlie's Farm", "Ordner/Film")
equal("after the end it can be started again", ok and #commands or err, 1)

-- the directory for the films
for _, case in ipairs({
	{"download_path sets the directory", "download_path=/media/filme;\n", "/media/filme"},
	{"download_path counts with an empty line behind it", "download_path=/media/filme;\n\n", "/media/filme"},
	{"download_path counts with another line around it", "a=1\ndownload_path=/media/filme;\nb=2\n", "/media/filme"},
	{"a directory with a space and an apostrophe works", "download_path=/media/Tom's Filme;\n", "/media/Tom's Filme"},
	{"without download_path the recording directory counts", "a=1\n", films},
	{"an empty download_path does not count", "download_path=;\n", films},
	{"a download_path that is switched off does not count", "#download_path=/media/filme;\n", films},
}) do
	write(tmp .. "/config/netzkino.conf", case[2])
	calls = download("Film", "Ordner/Film")
	equal(case[1], calls[1] and target(calls[1]), case[3] .. "/Film.mp4")
end
real_remove(tmp .. "/config/netzkino.conf")

real_execute("rm -r " .. tmp)
print(string.format("%d checks, %d failed", count, failures))
os.exit(failures == 0 and 0 or 1)
