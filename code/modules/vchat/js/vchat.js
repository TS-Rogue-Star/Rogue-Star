//The 'V' is for 'VORE' but you can pretend it's for Vue.js if you really want.

//////////////////////////////////////////////////////////////////////////////////////////
// Updated by Lira for Rogue Star September 2025 as part of a VChat enhancement package //
//////////////////////////////////////////////////////////////////////////////////////////
// Updated by Lira for Rogue Star December 2026: VChat Performance and History ///////////
//////////////////////////////////////////////////////////////////////////////////////////

(function(){
	// On 516 this is fairly pointless because we can use devtools if we want
	if(navigator.userAgent.indexOf("Trident") >= 0){
		let oldLog = console.log;
		console.log = function (message) {
			send_debug(message);
			oldLog.apply(console, arguments);
		};
		let oldError = console.error;
		console.error = function (message) {
			send_debug(message);
			oldError.apply(console, arguments);
		}
		window.onerror = function (message, url, line, col, error) {
		let stacktrace = "";
		if(error && error.stack) {
			stacktrace = error.stack;
		}
			send_debug(message+" ("+url+"@"+line+":"+col+") "+error+"|UA: "+navigator.userAgent+"|Stack: "+stacktrace);
		return true;
		}
	}
})();

// Button Controls that need background-color and text-color set.
var SKIN_BUTTONS = [
	/* Rpane */ "rpane.textb", "rpane.infob", "rpane.wikib", "rpane.forumb", "rpane.rulesb", "rpane.github", "rpane.discord", "rpane.mapb", "rpane.changelog",
	/* Mainwindow */ "mainwindow.saybutton", "mainwindow.mebutton", "mainwindow.hotkey_toggle"

];
// Windows or controls that need background-color set.
var SKIN_ELEMENTS = [
	/* Mainwindow */ "mainwindow", "mainwindow.mainvsplit", "mainwindow.tooltip",
	/* Rpane */ "rpane", "rpane.rpanewindow", "rpane.mediapanel",
];

function switch_ui_mode(options) {
	doWinset(SKIN_BUTTONS.reduce(function(params, ctl) {params[ctl + ".background-color"] = options.buttonBgColor; return params;}, {}));
	doWinset(SKIN_BUTTONS.reduce(function(params, ctl) {params[ctl + ".text-color"] = options.buttonTextColor; return params;}, {}));
	doWinset(SKIN_ELEMENTS.reduce(function(params, ctl) {params[ctl + ".background-color"] = options.windowBgColor; return params;}, {}));
	doWinset("infowindow", {
		"background-color": options.tabBackgroundColor,
		"text-color": options.tabTextColor
	});
	doWinset("infowindow.info", {
		"background-color": options.tabBackgroundColor,
		"text-color": options.tabTextColor,
		"highlight-color": options.highlightColor,
		"tab-text-color": options.tabTextColor,
		"tab-background-color": options.tabBackgroundColor
	});
}

function doWinset(control_id, params) {
	if (typeof params === 'undefined') {
		params = control_id;  // Handle single-argument use case.
		control_id = null;
	}
	let url = "byond://winset?";
	if (control_id) {
		url += ("id=" + control_id + "&");
	}
	url += Object.keys(params).map(function(ctl) {
		return ctl + "=" + encodeURIComponent(params[ctl]);
	}).join("&");
	window.location = url;
}

//Options for vchat
var vchat_opts = {
	msBeforeDropped: 30000, //No ping for this long, and the server must be gone
	cookiePrefix: "vst-", //If you're another server, you can change this if you want.
	alwaysShow: ["vc_looc", "vc_system"], //Categories to always display on every tab
	vchatTabsVer: 1.0 //Version of vchat tabs save 'file'
};

/***********
* If you are changing either tabBackgroundColor in dark or lightmode,
* lease keep this synchronized with code\modules\examine\examine.dm
* I cannot think of a elegant way to ensure it tracks these settings properly.
* As long as LIGHTMODE stays as "none", stuff should not break.
* Thank you!
************/

var DARKMODE_COLORS = {
	buttonBgColor: "#40628a",
	buttonTextColor: "#FFFFFF",
	windowBgColor: "#272727",
	highlightColor: "#009900",
	tabTextColor: "#FFFFFF",
	tabBackgroundColor: "#272727"
};

var LIGHTMODE_COLORS = {
	buttonBgColor: "none",
	buttonTextColor: "#000000",
	windowBgColor: "none",
	highlightColor: "#007700",
	tabTextColor: "#000000",
	tabBackgroundColor: "none"
};

/***********
*
* Setup Methods
*
************/

var domparser = new DOMParser();
var storage_system = undefined;

// LS only works in 515, and 516 adds a proprietary storage system
if(storageAvailable('serverStorage')){ // >= 516
	storage_system = window.serverStorage;
} else if (storageAvailable('localStorage')) { // <= 515
	storage_system = window.localStorage;
} else {
	send_debug("No storage system available, using cookies. Sad!");
}

//State-tracking variables
var vchat_state = {
	ready: false,

	//Userinfo as reported by byond
	byond_ip: null,
	byond_cid: null,
	byond_ckey: null,

	//Ping status
	lastPingReceived: 0,
	latency_sent: 0,

	//Last ID
	lastId: 0
}

/* eslint-disable-next-line no-unused-vars */ // Invoked directly by byond
function start_vchat() {
	//Instantiate Vue.js
	if('scrollRestoration' in window.history) window.history.scrollRestoration = 'manual'; // RS Add: VChat Performance and History (Lira, December 2026)
	start_vue();

	//Inform byond we're done
	vchat_state.ready = true;
	vueapp.startSession(); //RS Add: Pull history on load (Lira, September 2025)

	//I'll do my own winsets
	doWinset("htmloutput", {"is-visible": true});
	doWinset("oldoutput", {"is-visible": false});
	doWinset("chatloadlabel", {"is-visible": false});

	// RS Add: Workaround for client bug in 515.1642, hide using these methods too
	doWinset("htmloutput", {"size": "0x0"}); // 0,0 is 'take up all space'
	doWinset("oldoutput", {"size": "1x1"});
	doWinset("chatloadlabel", {"size": "1x1"});

	doWinset("htmloutput", {"pos": "0,0"});
	doWinset("oldoutput", {"pos": "999,999"});
	doWinset("chatloadlabel", {"pos": "999,999"});
	// RS Add End

	//Commence the pingening
	setInterval(check_ping, vchat_opts.msBeforeDropped);

	//For fun
	vchat_state.lastPingReceived = Date.now(); // RS Edit: VChat Performance and History (Lira, December 2026)
	//throw new Error("VChat Loaded!");

}

// RS Add: VChat Performance and History (Lira, December 2026)
class ChatHeightIndex {
	constructor(count, estimate) {
		this.estimate = estimate;
		this.capacity = 2 ** Math.ceil(Math.log2(Math.max(128, count)));
		this.deltas = new Float64Array(2 * this.capacity);
	}

	set(row, height) {
		let node = row + this.capacity;
		const change = (height || this.estimate) - this.estimate - this.deltas[node];
		if(!change) return;
		while(node) {
			this.deltas[node] += change;
			node >>= 1;
		}
	}

	before(row) {
		let pixels = row * this.estimate;
		if(row === this.capacity) return pixels + this.deltas[1];
		for(let node = row + this.capacity; node > 1; node >>= 1) {
			if(node & 1) pixels += this.deltas[node - 1];
		}
		return pixels;
	}

	locate(pixels, count) {
		let node = 1;
		for(let size = this.capacity / 2; size >= 1; size /= 2) {
			node *= 2;
			const left = size * this.estimate + this.deltas[node];
			if(pixels >= left) {
				pixels -= left;
				node++;
			}
		}
		return Math.min(count - 1, node - this.capacity);
	}
}

//Loads vue for chat usage
var vueapp;
// RS Edit: VChat Performance and History (Lira, December 2026)
function start_vue() {
	// RS Edit Start: Updated for Vue 3 (Lira, January 2026)
	/* eslint-disable-next-line no-undef */ // Present in vue.min.js, imported in HTML
	let {createApp, shallowReactive, markRaw, toRaw} = Vue;
	let heightIndex;
	let app = createApp({
		data: function() {
			return {
	// RS Edit End
			messages: [], //List o messages from byond
			archived_messages: shallowReactive([]), //Too old to show
			filteredArchive: shallowReactive([]),
			windowEnd: null, //How many messages in archive would be shown but aren't
			hasOlder: false,
			beforeId: '',
			olderCount: 0,
			historyPages: shallowReactive(new Map()),
			rowHeight: 16,
			windowSize: 100,
			rowHeights: markRaw(new Map()),
			historyError: '',
			historyBusy: false,
			shortPage: false,
			noOlderMatches: false,
			tabs: [ //Our tabs
				{name: "Main", categories: [], immutable: true, active: true}
			],
			unread_messages: {}, //Message categories that haven't been looked at since we got one of them
			editing: false, //If we're in settings edit mode
			paused: false, //Autoscrolling state (manual and automatic)
			manual_paused: false, //RS Add: Manual pause toggle (Lira, September 2025)
			scroll_paused: false, //RS Add: Auto pause when scrolled away from bottom (Lira, September 2025)
			latency: 0, //Not necessarily network latency, since the game server has to align the responses into ticks
			reconnecting: false, //If we've lost our connection
			ext_styles: "", //Styles for chat downloaded files
			is_admin: false,

			//Settings
			inverted: false, //Dark mode
			crushing: 3, //Combine similar messages
			animated: false, //Small CSS animations for new messages
			fontsize: 0.9, //Font size nudging
			lineheight: 130,
			//RS Add Start: Font support (Lira, September 2025)
			fontfamily_default: 'Verdana, Arial, sans-serif',
			fontfamily: 'Verdana, Arial, sans-serif',
			// RS Add End
			showingnum: 50, // RS Edit: Lock active messages to 50 (Lira, September 2025)

				// RS Add Start: New settings for export, history, and font (Lira, September 2025)
				pending_chatlog: null,
				autolog_saved_rounds: {},
				autolog: {
					running: false,
					status: '',
					error: '',
					queue: [],
					current: null,
					pendingRequestId: '',
					total: 0,
					completed: 0,
					failed: 0,
					skipped: 0,
					lastFilename: ''
				},
				autolog_request_counter: 0,
				chatlog_export_counter: 0,
				pending_chatlog_exports: {},
				round_selector: {
					visible: false,
					loading: false,
					options: [],
					error: '',
					totalMessages: 0,
					roundTotal: 0,
					currentOption: null
				},
				round_overview: {
					loading: false,
					loaded: false,
					error: '',
					totalMessages: 0,
					currentRoundId: '',
					options: [],
					requestId: ''
				},
				history_viewer: {
					visible: false,
					loading: false,
					error: '',
					messages: [],
					roundId: '',
					roundLabel: '',
					requestedRound: '',
					roundsLoading: false,
					messageCount: 0,
					resolvedRoundId: '',
					requestId: '',
					hasOlder: false,
					hasNewer: false
				},
				active_round_id: '',
				pending_main_round_id: '',
				pending_main_request_id: '', // RS Add: Prevent cleared chat (Lira, January 2026)
				main_request_counter: 0, // RS Add: Prevent cleared chat (Lira, January 2026)
				fontfamily_options: [
					{ label: 'Verdana (Default)', value: 'Verdana, Arial, sans-serif' },
					{ label: 'Bahnschrift', value: 'Bahnschrift, "Segoe UI", Arial, sans-serif' },
					{ label: 'Calibri', value: 'Calibri, "Segoe UI", Arial, sans-serif' },
					{ label: 'Century Gothic', value: '"Century Gothic", "Segoe UI", Arial, sans-serif' },
					{ label: 'Comic Sans MS', value: '"Comic Sans MS", "Comic Sans", cursive' },
					{ label: 'Consolas', value: 'Consolas, "Courier New", Courier, monospace' },
					{ label: 'Gabriola', value: 'Gabriola, "Segoe Script", "Segoe UI", cursive' },
					{ label: 'Ink Free', value: '"Ink Free", "Comic Sans MS", cursive' },
					{ label: 'Wingdings', value: 'Wingdings, "Segoe UI Symbol", sans-serif' },
					{ label: 'Georgia', value: 'Georgia, "Times New Roman", serif' },
					{ label: 'Impact', value: 'Impact, Haettenschweiler, "Arial Narrow Bold", sans-serif' },
					{ label: 'Palatino Linotype', value: '"Palatino Linotype", "Book Antiqua", Palatino, serif' },
					{ label: 'Segoe Script', value: '"Segoe Script", "Comic Sans MS", cursive' },
					{ label: 'Segoe UI', value: '"Segoe UI", Tahoma, Geneva, Verdana, sans-serif' }
				],
				// RS Add End

			//The table to map game css classes to our vchat categories
			type_table: [
				{
					matches: ".filter_say, .say, .emote, .emote_subtle", //VOREStation Edit
					becomes: "vc_localchat",
					pretty: "Local Chat",
					tooltip: "In-character local messages (say, emote, etc)",
					required: false,
					admin: false
				},
				{
					matches: ".filter_radio, .alert, .syndradio, .centradio, .airadio, .entradio, .comradio, .secradio, .engradio, .medradio, .sciradio, .supradio, .srvradio, .expradio, .radio, .deptradio, .newscaster",
					becomes: "vc_radio",
					pretty: "Radio Comms",
					tooltip: "All departments of radio messages",
					required: false,
					admin: false
				},
				{
					matches: ".filter_notice, .notice:not(.pm), .adminnotice, .info, .sinister, .cult",
					becomes: "vc_info",
					pretty: "Notices",
					tooltip: "Non-urgent messages from the game and items",
					required: false,
					admin: false
				},
				{
					matches: ".filter_warning, .warning:not(.pm), .critical, .userdanger, .italics",
					becomes: "vc_warnings",
					pretty: "Warnings",
					tooltip: "Urgent messages from the game and items",
					required: false,
					admin: false
				},
				{
					matches: ".filter_deadsay, .deadsay",
					becomes: "vc_deadchat",
					pretty: "Deadchat",
					tooltip: "All of deadchat",
					required: false,
					admin: false
				},
				{
					matches: ".filter_pray",
					becomes: "vc_pray",
					pretty: "Pray",
					tooltip: "Prayer messages",
					required: false,
					admin: false
				},
				{
					matches: ".ooc, .filter_ooc",
					becomes: "vc_globalooc",
					pretty: "Global OOC",
					tooltip: "The bluewall of global OOC messages",
					required: false,
					admin: false
				},
				//VOREStation Add Start
				{
					matches: ".nif",
					becomes: "vc_nif",
					pretty: "NIF Messages",
					tooltip: "Messages from the NIF itself and people inside",
					required: false,
					admin: false
				},
				//VOREStation Add End
				{
					matches: ".mentor_channel, .mentor",
					becomes: "vc_mentor",
					pretty: "Mentor messages",
					tooltip: "Mentorchat and mentor pms",
					required: false,
					admin: false
				},
				{
					matches: ".filter_pm, .pm",
					becomes: "vc_adminpm",
					pretty: "Admin PMs",
					tooltip: "Messages to/from admins ('adminhelps')",
					required: false,
					admin: false
				},
				{
					matches: ".filter_ASAY, .admin_channel",
					becomes: "vc_adminchat",
					pretty: "Admin Chat",
					tooltip: "ASAY messages",
					required: false,
					admin: true
				},
				{
					matches: ".filter_MSAY, .mod_channel",
					becomes: "vc_modchat",
					pretty: "Mod Chat",
					tooltip: "MSAY messages",
					required: false,
					admin: true
				},
				{
					matches: ".filter_ESAY, .event_channel",
					becomes: "vc_eventchat",
					pretty: "Event Chat",
					tooltip: "ESAY messages",
					required: false,
					admin: true
				},
				{
					matches: ".filter_combat, .danger",
					becomes: "vc_combat",
					pretty: "Combat Logs",
					tooltip: "Urist McTraitor has stabbed you with a knife!",
					required: false,
					admin: false
				},
				{
					matches: ".filter_adminlogs, .log_message",
					becomes: "vc_adminlogs",
					pretty: "Admin Logs",
					tooltip: "ADMIN LOG: Urist McAdmin has jumped to coordinates X, Y, Z",
					required: false,
					admin: true
				},
				{
					matches: ".filter_attacklogs",
					becomes: "vc_attacklogs",
					pretty: "Attack Logs",
					tooltip: "Urist McTraitor has shot John Doe",
					required: false,
					admin: true
				},
				{
					matches: ".filter_debuglogs",
					becomes: "vc_debuglogs",
					pretty: "Debug Logs",
					tooltip: "DEBUG: SSPlanets subsystem Recover().",
					required: false,
					admin: true
				},
				{
					matches: ".looc",
					becomes: "vc_looc",
					pretty: "Local OOC",
					tooltip: "Local OOC messages, always enabled",
					required: true
				},
				{
					matches: ".rlooc",
					becomes: "vc_rlooc",
					pretty: "Remote LOOC",
					tooltip: "Remote LOOC messages",
					required: false,
					admin: true
				},
				{
					matches: ".boldannounce, .filter_system",
					becomes: "vc_system",
					pretty: "System Messages",
					tooltip: "Messages from your client, always enabled",
					required: true
				},
				{
					matches: ".unsorted",
					becomes: "vc_unsorted",
					pretty: "Unsorted",
					tooltip: "Messages that don't have any filters.",
					required: false,
					admin: false
				}
			]
			};
		},
		mounted: function() {
			//Load our settings
			this.load_settings();

			let xhr = new XMLHttpRequest();
			xhr.open('GET', 'ss13styles.css');
			xhr.onreadystatechange = (function() {
				this.ext_styles = xhr.responseText;
			}).bind(this);
			xhr.send();

			// RS Add: Support archived messages (Lira, September 2025)
			this.$nextTick((function() {
				this.update_archived_filter(this.current_categories);
			}).bind(this));

			// RS Add Start: Updated scrolling (Lira, September 2025)
			this._suppress_scroll_update = true;
			this._boundScrollHandler = this.handle_window_scroll.bind(this);
			this._messageRows = document.querySelector('#messagebox .vchat-rows');
			window.addEventListener('mouseup', this.on_mouseup);
			window.addEventListener('resize', this.updateScrollLayout);
			window.addEventListener('pointerdown', this.beginScrollbarDrag);
			window.addEventListener('pointerup', this.endScrollbarDrag);
			window.addEventListener('pointercancel', this.endScrollbarDrag);
			window.addEventListener('blur', this.endScrollbarDrag);
			if(window.ResizeObserver) {
				this._chatObserver = new ResizeObserver(entries => {
					if(this.editing) return;
					this.measureRows(entries);
					if(this._layoutFrame || !entries.some(entry => entry.target === this._messageRows)) return;
					this._layoutFrame = window.requestAnimationFrame(() => {
						this._layoutFrame = null;
						this.updateScrollLayout();
					});
				});
				this._chatObserver.observe(this._messageRows);
			}
			try {
				window.addEventListener('scroll', this._boundScrollHandler, { passive: true });
			} catch(error) {
				void error; // RS Add: Vue 3 Migration (Lira, January 2026)
				window.addEventListener('scroll', this._boundScrollHandler);
			}
			this.$nextTick(() => {
				this._suppress_scroll_update = false;
				this.schedule_autoscroll();
			});
			// RS Add End
		},
		// RS Add: Scrolling Support (Lira, September 2025)
		beforeUnmount: function() { // RS Edit: Vue 3 Migration (Lira, January 2026)
			clearTimeout(this._seekTimer);
			clearTimeout(this._scrollbarDrag?.release);
			window.removeEventListener('scrollend', this.endScrollbarDrag);
			window.removeEventListener('mouseup', this.on_mouseup);
			window.removeEventListener('resize', this.updateScrollLayout);
			window.removeEventListener('pointerdown', this.beginScrollbarDrag);
			window.removeEventListener('pointerup', this.endScrollbarDrag);
			window.removeEventListener('pointercancel', this.endScrollbarDrag);
			window.removeEventListener('blur', this.endScrollbarDrag);
			if(this._chatObserver) this._chatObserver.disconnect();
			window.cancelAnimationFrame(this._layoutFrame);
			if(this._boundScrollHandler) {
				window.removeEventListener('scroll', this._boundScrollHandler);
				this._boundScrollHandler = null;
			}
		},
		watch: {
			reconnecting: function(newSetting, oldSetting) {
				if(newSetting == true && oldSetting == false) {
					this.internal_message("Your client has lost connection to the server, or there is severe lag. Your client will reconnect if possible.");
				} else if (newSetting == false && oldSetting == true) {
					this.internal_message("Your client has reconnected to the server.");
				}
			},
			//Save the inverted setting to LS
			inverted: function (newSetting) {
				set_storage("darkmode",newSetting);
				if(newSetting) { //Special treatment for <body> which is outside Vue's scope and has custom css
					document.body.classList.add("inverted");
					switch_ui_mode(DARKMODE_COLORS);
				} else {
					document.body.classList.remove("inverted");
					switch_ui_mode(LIGHTMODE_COLORS);
				}
			},
			crushing: function (newSetting) {
				set_storage("crushing",newSetting);
			},
			animated: function (newSetting) {
				set_storage("animated",newSetting);
			},
			fontsize: function (newSetting, oldSetting) {
				if(isNaN(newSetting)) { //Numbers only
					this.fontsize = oldSetting;
					return;
				}
				if(newSetting < 0.2) {
					this.fontsize = 0.2;
				} else if(newSetting > 5) {
					this.fontsize = 5;
				}
				set_storage("fontsize",newSetting);
			},
			lineheight: function (newSetting, oldSetting) {
				if(!isFinite(newSetting)) { //Integers only
					this.lineheight = oldSetting;
					return;
				}
				if(newSetting < 100) {
					this.lineheight = 100;
				} else if(newSetting > 200) {
					this.lineheight = 200;
				}
				set_storage("lineheight",newSetting);
			},
			// RS Add: Font selection support (Lira, September 2025)
			fontfamily: function(newSetting, oldSetting) {
				if(typeof newSetting !== 'string') {
					let fallback = (typeof oldSetting === 'string' && oldSetting.trim().length) ? oldSetting.trim() : this.fontfamily_default;
					this.fontfamily = fallback;
					set_storage("fontfamily", fallback);
					return;
				}
				let trimmed = newSetting.trim();
				if(!trimmed.length) {
					this.fontfamily = this.fontfamily_default;
					set_storage("fontfamily", this.fontfamily);
					return;
				}
				if(this.fontfamily !== trimmed) {
					this.fontfamily = trimmed;
				}
				let optionExists = this.fontfamily_options.some(function(option) {
					return option && option.value === trimmed;
				});
				if(!optionExists) {
					let label = trimmed.split(',')[0] || '';
					label = label.replace(/['"]/g, '').trim();
					if(!label.length) {
						label = 'Custom';
					}
					this.fontfamily_options.push({ label: label, value: trimmed });
				}
				set_storage("fontfamily", trimmed);
			},
			//RS Edit: Locked to 50 (Lira, September 2025)
			showingnum: function () {
				this.showingnum = 50;
				set_storage("showingnum", this.showingnum);
			},
			current_categories: function(newSetting) {
				// RS Add: Update category archive (Lira, September 2025)
				this.noOlderMatches = false;
				this.update_archived_filter(newSetting); // RS Add: Show archived messages in categories (Lira, September 2025)
				this.scroll_paused = false;
				clearTimeout(this._seekTimer);
				this.update_pause_state();
				this.resetWindowToLatest();
			},
			editing: function(open) {
				if(open) {
					if(!this.round_overview.loaded && !this.round_overview.loading) this.request_round_overview();
				} else {
					if(this._savedScroll == null) this.windowEnd = null;
					this.$nextTick(() => {
						if(this.paused) {
							if(this._savedAnchor?.row.isConnected) this.alignScrollAnchor(this._savedAnchor);
							else window.scrollTo(0, this._savedScroll ?? document.documentElement.scrollHeight);
						}
						this.updateScrollLayout();
						this.syncScrollPosition();
						this.schedule_autoscroll();
					});
				}
			}
		},
		computed: {
			// RS Add: VChat Focus (Lira, December 2026)
			canFocusMap: function() {
				return !this.editing && !this.history_viewer.visible && !this.round_selector.visible;
			},
			//Which tab is active?
			active_tab: function() {
				//Had to polyfill this stupid .find since IE doesn't have EC6
				let tab = this.tabs.find( function(tab) {
					return tab.active;
				});
				return tab;
			},
			//What color does the latency pip get?
			ping_classes: function() {
				if(!this.latency) {
					return this.reconnecting ? "red" : "green"; //Standard
				}

				if (this.latency == "?") { return "grey"; } //Waiting for latency test reply
				else if(this.latency < 0 ) {return "red"; }
				else if(this.latency <= 200) { return "green"; }
				else if(this.latency <= 400) { return "yellow"; }
				else { return "grey"; }
			},
			current_categories: function() {
				if(this.active_tab == this.tabs[0]) {
					return []; //Everything, no filtering, special case for speed.
				} else {
					return this.active_tab.categories.concat(vchat_opts.alwaysShow);
				}
			},
			shown_messages: function() { //Used on filtered tabs, but not "Main" because it has 0len categories list, which bypasses filtering for speed
				return this.apply_filter(this.messages, this.current_categories);
			},
			archive: function() {
				return this.current_categories.length ? this.filteredArchive : this.archived_messages;
			},
			historyIndex: function() {
				const pages = [];
				let length = 0;
				const count = Math.ceil(this.olderCount / this.showingnum);
				for(let i = count - 1; i >= 0; i--) {
					const offset = i * this.showingnum;
					const rows = this.historyPages.get(offset)?.shown;
					const size = rows ? rows.length : Math.min(this.showingnum, this.olderCount - offset);
					pages.push({offset, start: length, end: length + size, rows});
					length += size;
				}
				return {pages, length};
			},
			rowCount: function() {
				return this.historyIndex.length + this.archive.length + this.shown_messages.length;
			},
			rowLayout: function() {
				const history = this.historyIndex;
				const archive = this.archive;
				const length = archive.length;
				const count = this.rowCount;
				const heights = this.rowHeights;
				if(!heightIndex || heightIndex.capacity < count || heightIndex.estimate !== this.rowHeight ||
					heightIndex.heights !== heights || heightIndex.historyLength !== history.length ||
					heightIndex.archive !== archive || heightIndex.archived > length) {
					heightIndex = new ChatHeightIndex(count, this.rowHeight);
					heightIndex.heights = heights;
					heightIndex.historyLength = history.length;
					heightIndex.archive = archive;
					heightIndex.archived = 0;
					for(const page of history.pages) {
						if(!page.rows) continue;
						for(let i = 0; i < page.rows.length; i++) {
							heightIndex.set(page.start + i, heights.get(page.rows[i].id));
						}
					}
				}
				const archived = toRaw(archive);
				for(let i = heightIndex.archived; i < length; i++) {
					heightIndex.set(history.length + i, heights.get(archived[i].id));
				}
				heightIndex.archived = length;
				this.shown_messages.forEach((message, i) => {
					heightIndex.set(history.length + length + i, heights.get(message.id));
				});
				return {
					index: heightIndex,
					top: heightIndex.before(this.visibleStart),
					bottom: heightIndex.before(count) - heightIndex.before(this.visibleEnd)
				};
			},
			visibleEnd: function() {
				return this.windowEnd === null ? this.rowCount : Math.min(this.windowEnd, this.rowCount);
			},
			visibleStart: function() {
				return Math.max(0, this.visibleEnd - this.windowSize);
			},
			visibleMessages: function() {
				const {pages, length} = this.historyIndex;
				const start = this.visibleStart;
				const end = this.visibleEnd;
				const visible = [];
				if(start < length) {
					for(const page of pages) {
						if(page.start >= end) break;
						if(page.end <= start) continue;
						const from = Math.max(start, page.start);
						const to = Math.min(end, page.end);
						if(page.rows) {
							visible.push(...page.rows.slice(from - page.start, to - page.start));
						} else {
							visible.push({id: 'gap-' + page.offset, offset: page.offset, gap: to - from});
						}
					}
				}
				if(end <= length) return visible;
				const archive = this.archive;
				visible.push(...archive.slice(Math.max(0, start - length), end - length));
				const live = length + archive.length;
				if(end > live) visible.push(...this.shown_messages.slice(Math.max(0, start - live), end - live));
				return visible;
			},
			// RS Add: Add filtering to history based on tab (Lira, September 2025)
			filtered_history_messages: function() {
				let messages = Array.isArray(this.history_viewer.messages) ? this.history_viewer.messages : [];
				let categories = this.current_categories;
				if(!Array.isArray(categories) || !categories.length) {
					return messages;
				}

				return messages.filter(function(entry) {
					if(!entry || typeof entry !== 'object') {
						return false;
					}
					let category = typeof entry.category === 'string' && entry.category.length ? entry.category : 'vc_unsorted';
					return categories.indexOf(category) > -1;
				});
			},
			// RS Add Start: Logging Enhancements (Lira, June 2026)
			canMarkRoundsSaved: function() {
				return !this.autolog.running && this.round_overview.loaded && !this.round_overview.loading;
			},
			autolog_completed_rounds: function() {
				return this.get_completed_round_options();
			},
			autolog_unsaved_rounds: function() {
				return this.get_unsaved_completed_round_options();
			}
			// RS Add End
		},
		methods: {
			//Load the chat settings
			load_settings: function() {
				this.inverted = !!get_storage("darkmode", false); // RS Edit: Toggle fix (Lira, January 2026)
				this.crushing = get_storage("crushing", 3);
				this.animated = !!get_storage("animated", false); // RS Edit: Toggle fix (Lira, January 2026)
				this.fontsize = get_storage("fontsize", 0.9);
				this.lineheight = get_storage("lineheight", 130);
				this.fontfamily = get_storage("fontfamily", this.fontfamily_default); // RS Add: Font setting (Lira, September 2025)
				// RS Edit Start: Active messages locked to 50 (Lira, September 2025)
				this.showingnum = 50;
				set_storage("showingnum", this.showingnum);
				// RS Edit End

				if(isNaN(this.crushing)){this.crushing = 3;} //This used to be a bool (03-02-2020)
				if(isNaN(this.fontsize)){this.fontsize = 0.9;} //This used to be a string (03-02-2020)
				// RS Add Start: Font support (Lira, September 2025)
				if(typeof this.fontfamily !== 'string' || !this.fontfamily.trim().length){this.fontfamily = this.fontfamily_default;}
				else {
					this.fontfamily = this.fontfamily.trim();
				}

				let hasFontOption = this.fontfamily_options.some(function(option) {
					return option && option.value === this.fontfamily;
				}, this);
				if(!hasFontOption) {
					let label = this.fontfamily.split(',')[0] || '';
					label = label.replace(/['"]/g, '').trim();
					if(!label.length) {
						label = 'Custom';
					}
					this.fontfamily_options.push({ label: label, value: this.fontfamily });
				}
				// RS Add End

				this.load_autolog_saved_rounds(); // RS Add: Logging Enhancements (Lira, June 2026)
				this.load_tabs();
			},
			// RS Add Start: Logging Enhancements (Lira, June 2026)
			get_autolog_ckey: function() {
				let ckey = vchat_state.byond_ckey || get_storage("ckey", "");
				if(typeof ckey !== 'string') {
					return '';
				}
				return ckey;
			},
			load_autolog_saved_rounds: function() {
				let ckey = this.get_autolog_ckey();
				let raw = get_storage("saved_rounds_v1", "");
				let manifest = null;
				if(typeof raw === 'string' && raw.length) {
					try {
						manifest = JSON.parse(raw);
					} catch(error) {
						void error;
						manifest = null;
					}
				}
				if(!manifest || typeof manifest !== 'object' || manifest.ckey !== ckey || !manifest.rounds || typeof manifest.rounds !== 'object') {
					this.autolog_saved_rounds = {};
					return;
				}
				this.autolog_saved_rounds = manifest.rounds;
			},
			save_autolog_saved_rounds: function() {
				let ckey = this.get_autolog_ckey();
				let manifest = {
					ckey: ckey,
					rounds: this.autolog_saved_rounds || {}
				};
				set_storage("saved_rounds_v1", JSON.stringify(manifest));
			},
			is_round_marked_saved: function(roundId) {
				return !!(roundId && this.autolog_saved_rounds && this.autolog_saved_rounds[roundId]);
			},
			is_round_finished: function(option) {
				return !!(option && option.id && !option.isCurrent && !option.isOpen);
			},
			is_round_export_saved: function(option) {
				return this.is_round_finished(option) && this.is_round_marked_saved(option.id);
			},
			markRoundsSaved: function(rounds, filename) {
				if(!rounds.length) return;
				const savedAt = Date.now();
				for(const option of rounds) {
					this.autolog_saved_rounds[option.id] = {
						saved_at: savedAt,
						filename,
						message_count: option.messageCount
					};
				}
				this.save_autolog_saved_rounds();
			},
			get_completed_round_options: function() {
				let options = this.round_overview && Array.isArray(this.round_overview.options) ? this.round_overview.options : [];
				return options.filter(option => this.is_round_finished(option));
			},
			get_unsaved_completed_round_options: function() {
				let completed = this.get_completed_round_options();
				return completed.filter(function(option) {
					return !this.is_round_marked_saved(option.id);
				}, this);
			},
			mark_retained_rounds_saved: function() {
				if(!this.canMarkRoundsSaved) return;
				if(!storage_system) {
					this.autolog.error = "Unable to track saved rounds because VChat storage is unavailable.";
					this.autolog.status = '';
					return;
				}
				this.load_autolog_saved_rounds();
				let completed = this.get_completed_round_options();
				this.markRoundsSaved(completed, '');
				this.autolog.error = '';
				this.autolog.status = completed.length ? ("Marked " + completed.length + " retained completed round(s) as saved.") : "No completed rounds are currently retained.";
			},
			reset_autolog_saved_rounds: function() {
				if(!storage_system) {
					this.autolog.error = "Unable to track saved rounds because VChat storage is unavailable.";
					this.autolog.status = '';
					return;
				}
				this.autolog_saved_rounds = {};
				this.save_autolog_saved_rounds();
				this.autolog.error = '';
				this.autolog.status = "Saved-round tracking has been reset.";
			},
			// RS Add End
			load_tabs: function() {
				let loadstring = get_storage("tabs")
				if(!loadstring)
					return;
				let loadfile;
				try {
					loadfile = JSON.parse(loadstring);
				} catch {
					loadfile = null;
				}
				//Malformed somehow.
				if(!loadfile || !Array.isArray(loadfile.tabs)) {
					this.internal_message("There was a problem loading your tabs. Any new ones you make will be saved, however.");
					return;
				}
				//Version is old? Sorry.
				if(loadfile.version !== vchat_opts.vchatTabsVer) {
					this.internal_message("Your saved tabs are for an older version of VChat and must be recreated, sorry.");
					return;
				}

				loadfile.tabs.forEach(tab => {
					if(tab && typeof tab.name === 'string' && Array.isArray(tab.categories)) {
						const categories = tab.categories.filter(value => typeof value === 'string');
						this.tabs.push({name: tab.name, categories, immutable: false, active: false});
					}
				});
			},
			save_tabs: function() {
				let savefile = {
					version: vchat_opts.vchatTabsVer,
					tabs: []
				}

				//The tabs contain a bunch of vue stuff that gets funky when you try to serialize it with stringify, so we 'purify' it
				this.tabs.forEach(function(tab){
					if(tab.immutable)
						return;

					let name = tab.name;

					let categories = [];
					tab.categories.forEach(function(category){categories.push(category);});

					let cleantab = {name: name, categories: categories, immutable: false, active: false}

					savefile.tabs.push(cleantab);
				});

				let savestring = JSON.stringify(savefile);
				set_storage("tabs", savestring);
			},
			//Change to another tab
			switchtab: function(tab) {
				if(tab == this.active_tab) return;
				this.active_tab.active = false;
				tab.active = true;

				tab.categories.forEach( function(cls) {
					this.unread_messages[cls] = 0;
				}, this);
			},
			// RS Add Start: Prevent chat clear (Lira, January 2026)
			is_category_checked: function(type) {
				if(!type || typeof type !== 'object') {
					return false;
				}
				if(type.required) {
					return true;
				}
				let tab = this.active_tab;
				if(!tab || !Array.isArray(tab.categories)) {
					return false;
				}
				return tab.categories.indexOf(type.becomes) > -1;
			},
			toggle_category: function(type, event) {
				if(!type || typeof type !== 'object') {
					return;
				}
				let tab = this.active_tab;
				if(!tab || tab.immutable || type.required) {
					return;
				}
				if(!Array.isArray(tab.categories)) {
					tab.categories = [];
				}
				let value = type.becomes;
				if(typeof value !== 'string' || !value.length) {
					return;
				}
				let checked = !!(event && event.target && event.target.checked);
				let index = tab.categories.indexOf(value);
				if(checked) {
					if(index === -1) {
						tab.categories.push(value);
					}
				} else if(index !== -1) {
					tab.categories.splice(index, 1);
				}
				this.save_tabs();
			},
			// RS Add End
			//Toggle edit mode
			editmode: function() {
				if(!this.editing) {
					this._savedScroll = window.pageYOffset;
					this._savedAnchor = this.scrollAnchor();
				}
				this.editing = !this.editing;
				this.save_tabs();
				if(this.canFocusMap) focusMapWindow(); // RS Add: VChat Focus (Lira, December 2026)
			},
			//Toggle autoscroll
			pause: function() {
			// RS Add Start: Enhanced pause function (Lira, September 2025)
				if(this.paused) {
					this.resume_autoscroll();
					return;
				}
				this.manual_paused = true;
				this.update_pause_state();
				if(!this.editing) this.syncScrollPosition();
			},
			update_pause_state: function() {
				let shouldPause = this.manual_paused || this.scroll_paused;
				if(this.paused !== shouldPause) {
					this.paused = shouldPause;
				}
			},
			// RS Add Start: Vue 3 Migration (Lira, January 2026)
			schedule_autoscroll: function() {
				if(this.editing || this.paused || this._scrollPending) return;
				this._scrollPending = true;
				this.$nextTick(() => {
					this._scrollPending = false;
					if(!this.editing && !this.paused) {
						this.scroll_to_latest(); // RS Add: Updated scrolling (Lira, September 2025)
					}
				});
			},
			// RS Add End
			resume_autoscroll: function() {
				this.windowEnd = null;
				this.manual_paused = false;
				this.scroll_paused = false;
				this.$nextTick(() => {
					this.update_pause_state();
					this.schedule_autoscroll();
				});
			},
			resetWindowToLatest: function() {
				this.windowEnd = null;
				this._savedScroll = this._savedAnchor = null;
				if(!this.editing && this.paused) this.$nextTick(this.scroll_to_latest);
				else this.schedule_autoscroll();
			},
			beginScrollbarDrag: function(event) {
				if(this._scrollbarDrag?.release) this.endScrollbarDrag();
				const root = document.documentElement;
				if(this.editing || !this.rowCount || event.button !== 0 || event.clientX < root.clientWidth ||
					root.scrollHeight <= window.innerHeight || this._scrollbarDrag) return;
				const rows = this._messageRows;
				const bounds = rows.getBoundingClientRect();
				const box = rows.parentElement;
				const top = box.firstElementChild.getBoundingClientRect().top;
				const height = box.lastElementChild.getBoundingClientRect().bottom - top;
				this.measureRows();
				this._scrollbarDrag = {height, origin: top + window.pageYOffset, count: this.rowCount};
				this.anchorDrag(this._scrollbarDrag, bounds);
				box.style.height = box.getBoundingClientRect().height + 'px';
				box.style.overflow = 'clip';
				rows.style.position = 'fixed';
				rows.style.width = bounds.width + 'px';
				rows.style.top = bounds.top + 'px';
			},
			measureRows: function(entries) {
				const heights = this.rowHeights;
				if(entries) {
					let changed = false;
					for(const entry of entries) {
						const id = Number(entry.target.dataset.vchatId);
						const height = entry.contentRect.height;
						if(id && height > 0 && entry.target.isConnected && heights.get(id) !== height) {
							heights.set(id, height);
							changed = true;
						}
					}
					if(!changed) return;
				}
				const index = this.rowLayout.index;
				const rows = this._messageRows.children;
				const messages = this.visibleMessages;
				let offset = this.visibleStart;
				for(let i = 0; i < messages.length; i++) {
					const {id, gap} = messages[i];
					if(gap) {
						offset += gap;
						continue;
					}
					if(!entries && Number(rows[i]?.dataset.vchatId) === id) {
						const height = rows[i].getBoundingClientRect().height;
						if(height > 0) heights.set(id, height);
					}
					index.set(offset++, heights.get(id));
				}
			},
			anchorDrag: function(drag, bounds, shift = 0) {
				drag.position = this.scrollPosition();
				const offset = drag.origin + drag.position * drag.height - window.pageYOffset - bounds.top + shift;
				const index = this.rowLayout.index;
				const total = index.before(Math.min(drag.count, this.rowCount));
				drag.pixel = Math.min(total, Math.max(0, index.before(this.visibleStart) + offset));
			},
			endScrollbarDrag: function(event) {
				const drag = this._scrollbarDrag;
				if(!drag) return;
				if(event?.type === 'pointerup') {
					if(!drag.release) {
						window.addEventListener('scrollend', this.endScrollbarDrag);
						drag.release = setTimeout(this.endScrollbarDrag, 80);
					}
					return;
				}
				clearTimeout(drag.release);
				window.removeEventListener('scrollend', this.endScrollbarDrag);
				const atBottom = this.is_near_bottom();
				const rows = this._messageRows;
				const anchor = {row: rows, top: rows.getBoundingClientRect().top};
				this._scrollbarDrag = null;
				rows.parentElement.style.height = '';
				rows.parentElement.style.overflow = '';
				rows.style.position = rows.style.width = rows.style.top = '';
				if(this.editing) return;
				if(atBottom) {
					if(!this.manual_paused || this.scroll_paused) this.resume_autoscroll();
				} else if(this.paused) {
					this.restoreAnchor(anchor);
				}
			},
			updateScrollLayout: function() {
				if(this.editing || window.innerHeight <= 1 || this._scrollbarDrag) return;
				const rows = this._messageRows;
				const style = getComputedStyle(rows);
				const line = parseFloat(style.lineHeight);
				if(!line) return;
				const menuHeight = document.getElementById('topmenu').offsetHeight;
				const viewport = window.innerHeight - menuHeight;
				const size = Math.max(this.showingnum * 2, Math.ceil(viewport / line) + this.showingnum);
				const layout = rows.getBoundingClientRect().width + ':' + line + ':' + style.fontSize + ':' + this.fontfamily;
				if(layout !== this._layout || size !== this.windowSize) {
					const anchor = this.paused && (this._savedAnchor?.row.isConnected ? this._savedAnchor : this.scrollAnchor());
					if(layout !== this._layout) {
						this._layout = layout;
						this._sampled = false;
						this.rowHeights = markRaw(new Map());
						this.rowHeight = line;
						this.measureRows();
					}
					this.windowSize = size;
					if(this.paused && this.rowCount) {
						if(anchor) {
							if(anchor.top + anchor.row.getBoundingClientRect().height <= menuHeight) anchor.top = menuHeight - 1;
							const end = anchor.index + size - Math.floor(this.showingnum / 2);
							this.windowEnd = Math.min(this.rowCount, Math.max(size, end));
							this.restoreAnchor(anchor);
						} else {
							this.seekWindow();
						}
					} else {
						this.schedule_autoscroll();
					}
				} else if(this.paused && this._savedAnchor?.row.isConnected && this._lastScrollY === window.pageYOffset) {
					this.alignScrollAnchor(this._savedAnchor);
					this.syncScrollPosition();
				}
				if(!this._sampled && !this.paused && rows.childElementCount >= this.showingnum) {
					let count = 0;
					let height = 0;
					for(const message of this.visibleMessages) {
						const measured = this.rowHeights.get(message.id);
						if(!measured) continue;
						height += Math.min(line * 3, measured);
						count++;
					}
					if(count >= this.showingnum) {
						this._sampled = true;
						this.rowHeight = Math.max(line, height / count);
						this.$nextTick(this.schedule_autoscroll);
					}
				}
				this.shortPage = this.hasOlder && rows.offsetHeight <= viewport;
				if(!this.paused && !this.is_near_bottom()) this.schedule_autoscroll();
			},
			scroll_to_latest: function() {
				if(window.innerHeight <= 1 || this._scrollbarDrag) return;
				window.scrollTo(0, document.documentElement.scrollHeight);
				this.syncScrollPosition();
			},
			handle_window_scroll: function() {
				if(this._suppress_scroll_update || this.editing || window.innerHeight <= 1) return;
				const y = window.pageYOffset;
				const previous = this._lastScrollY ?? y;
				this._lastScrollY = y;
				if(y === previous) return;
				if(this.olderCount) this.noOlderMatches = false;
				if(this._scrollbarDrag) {
					this.scroll_paused = true;
					this.update_pause_state();
					this.seekWindow();
					return;
				}
				const atBottom = this.is_near_bottom();
				if(atBottom && y > previous && (this.paused || this.windowEnd !== null)) {
					this.resume_autoscroll();
					return;
				}
				this.scroll_paused = !atBottom;
				this.update_pause_state();
				const bounds = this._messageRows.getBoundingClientRect();
				const edge = Math.min(150, this.showingnum * this.rowHeight / 4);
				if((y < previous && this.visibleStart && bounds.top >= -edge) ||
					(y > previous && this.visibleEnd < this.rowCount && bounds.bottom <= window.innerHeight + edge)) {
					this.moveWindow(y < previous ? -1 : 1);
				} else if(this.hasOlder && !this.visibleStart && y < previous && y <= edge && !this.historyError && !this.noOlderMatches) {
					this.showOlder();
				} else {
					this.syncScrollPosition();
				}
			},
			syncScrollPosition: function() {
				this._lastScrollY = window.pageYOffset;
				if(this.scroll_paused && !this.manual_paused && !this._scrollbarDrag &&
					this.visibleEnd === this.rowCount && this.is_near_bottom()) {
					this.resume_autoscroll();
					return;
				}
				this._savedAnchor = this.paused ? this.scrollAnchor() : null;
				this.checkHistoryGaps();
			},
			is_near_bottom: function() {
				return document.documentElement.scrollHeight - (window.pageYOffset + window.innerHeight) <= 12;
			// RS Add End
			},
			//Create a new tab (stupid lack of classes in ES5...)
			newtab: function() {
				this.tabs.push({
					name: "New Tab",
					categories: [],
					immutable: false,
					active: false
				});
				this.switchtab(this.tabs[this.tabs.length - 1]);
				this.save_tabs();
			},
			//Rename an existing tab
			renametab: function() {
				if(this.active_tab.immutable) {
					return;
				}
				let tabtorename = this.active_tab;
				let newname = window.prompt("Type the desired tab name:", tabtorename.name);
				if(newname === null || newname === "" || tabtorename === null) {
					return;
				}
				tabtorename.name = newname;
				this.save_tabs();
			},
			//Delete the currently active tab
			deltab: function(tab) {
				if(!tab) {
					tab = this.active_tab;
				}
				if(tab.immutable) {
					return;
				}
				const index = this.tabs.indexOf(tab);
				if(index <= 0) return;
				if(tab === this.active_tab) this.switchtab(this.tabs[0]);
				this.tabs.splice(index, 1);
				this.save_tabs();
			},
			movetab: function(tab, shift) {
				if(!tab || tab.immutable) {
					return;
				}
				let at = this.tabs.indexOf(tab);
				let to = at + shift;
				if(at <= 0 || to <= 0 || to >= this.tabs.length) return;
				this.tabs.splice(to, 0, this.tabs.splice(at, 1)[0]);
				this.save_tabs();
			},
			tab_unread_count: function(tab) {
				let unreads = 0;
				let thisum = this.unread_messages;
				tab.categories.find( function(cls){
					if(thisum[cls]) {
						unreads += thisum[cls];
					}
				});
				return unreads;
			},
			tab_unread_categories: function(tab) {
				let unreads = false;
				let thisum = this.unread_messages;
				tab.categories.find( function(cls){
					if(thisum[cls]) {
						unreads = true;
						return true;
					}
				});

				return { red: unreads, grey: !unreads};
			},
			// RS Add: Reset and load chat log (Lira, September 2025)
			reset_chat_log: function() {
				this._sampled = false;
				this.rowHeights = markRaw(new Map());
				this.messages.splice(0);
				this.archived_messages.splice(0);
				this.filteredArchive.splice(0);
				this.windowEnd = null;
				this.beforeId = '';
				this.olderCount = 0;
				this.historyPages.clear();
				clearTimeout(this._seekTimer);
				this.noOlderMatches = false;
				this.hasOlder = false;
				this.historyError = '';
				this.unread_messages = {};
			},
			attempt_archive: function() {
				let wiggle = 20; //Wiggle room to prevent hysterisis effects. Slice off 20 at a time.
				//Pushing out old messages
				if(this.messages.length > this.showingnum) {//Time to slice off old messages
					let too_old = this.messages.splice(0,wiggle); //We do a few at a time to avoid doing it too often
					Array.prototype.push.apply(this.archived_messages, too_old); //ES6 adds spread operator. I'd use it if I could.
					this.append_archived_messages(too_old); // RS Add: Add archived messages (Lira, September 2025)
				}/*
				//Pulling back old messages
				} else if(this.messages.length < (this.showingnum - wiggle)) { //Sigh, repopulate old messages
					let too_new = this.archived_messages.splice(this.messages.length - (this.showingnum - wiggle));
					Array.prototype.shift.apply(this.messages, too_new);
				}
				*/
			},
			// RS Add Start: Enhanced history support (Lira, September 2025)
			append_archived_messages: function(messages) {
				if(this.current_categories.length) {
					this.filteredArchive.push(...this.apply_filter(messages, this.current_categories));
				}
			},
			update_archived_filter: function(categories) {
				for(const [offset, page] of this.historyPages) {
					this.historyPages.set(offset, {rows: page.rows, shown: this.apply_filter(page.rows, categories)});
				}
				//Clean up the array
				this.filteredArchive = shallowReactive(categories.length
					? this.apply_filter(this.archived_messages, categories) : []); // RS Add: Archived message support (Lira, September 2025)
			},
			scrollAnchor: function() {
				const top = document.getElementById('topmenu').offsetHeight;
				const rows = this._messageRows.children;
				let first = 0;
				let end = rows.length;
				while(first < end) {
					const mid = Math.floor((first + end) / 2);
					if(rows[mid].getBoundingClientRect().bottom <= top) first = mid + 1;
					else end = mid;
				}
				for(let i = first; i < rows.length; i++) {
					const row = rows[i];
					const bounds = row.getBoundingClientRect();
					if(bounds.top >= window.innerHeight) break;
					if(!row.hasAttribute('data-vchat-id')) continue;
					let index = this.visibleStart + i;
					if(this.visibleStart < this.historyIndex.length) {
						for(const gap of this._messageRows.querySelectorAll('[data-gap-size]')) {
							if(gap.getBoundingClientRect().top >= bounds.top) break;
							index += Number(gap.dataset.gapSize) - 1;
						}
					}
					return {row, index, top: bounds.top};
				}
			},
			scrollPosition: function() {
				const range = Math.max(1, document.documentElement.scrollHeight - window.innerHeight);
				return Math.min(1, Math.max(0, window.pageYOffset / range));
			},
			seekWindow: async function(anchor) {
				const drag = this._scrollbarDrag;
				if(drag && anchor) {
					await this.$nextTick();
					if(this._scrollbarDrag !== drag || this.editing) return;
					if(anchor.row.isConnected) {
						this.measureRows();
						const shift = anchor.row.getBoundingClientRect().top - anchor.top;
						this.anchorDrag(drag, this._messageRows.getBoundingClientRect(), shift);
					}
				}
				const position = this.scrollPosition();
				const count = drag ? Math.min(drag.count, this.rowCount) : this.rowCount;
				if(!count) return;
				const index = this.rowLayout.index;
				const total = index.before(count);
				let pixel = position * total;
				if(drag && drag.position > 0 && drag.position < 1) {
					pixel = position < drag.position ? drag.pixel * position / drag.position
						: total - (total - drag.pixel) * (1 - position) / (1 - drag.position);
				}
				const target = index.locate(pixel, count);
				const top = index.before(target);
				const fraction = (pixel - top) / (index.before(target + 1) - top);
				const step = Math.floor(this.showingnum / 2);
				const start = Math.floor((target - position * (this.windowSize - step)) / step) * step;
				const end = Math.min(count, Math.max(this.windowSize, start + this.windowSize));
				const refresh = this.visibleEnd !== end || anchor !== undefined;
				this.windowEnd = end;
				await this.$nextTick();
				if(!this.paused || this.editing || this._scrollbarDrag !== drag || this.visibleEnd !== end) return;
				if(refresh) this.measureRows();
				const measured = index.before(target);
				const point = measured + fraction * (index.before(target + 1) - measured);
				if(drag) {
					drag.position = position;
					drag.pixel = point;
					const offset = point - index.before(this.visibleStart);
					this._messageRows.style.top = drag.origin + position * drag.height - window.pageYOffset - offset + 'px';
					this.checkHistoryGaps();
					return;
				}
				const range = document.documentElement.scrollHeight - window.innerHeight;
				window.scrollTo(0, position * range + point - position * index.before(count));
				this.syncScrollPosition();
			},
			alignScrollAnchor: function(anchor) {
				const shift = anchor.row.getBoundingClientRect().top - anchor.top;
				if(Math.abs(shift) >= 0.5) window.scrollBy(0, shift);
			},
			restoreAnchor: async function(anchor) {
				await this.$nextTick();
				if(this.editing || this._scrollbarDrag) return;
				if(this.paused && anchor && anchor.row.isConnected) {
					this.alignScrollAnchor(anchor);
				}
				this.syncScrollPosition();
			},
			moveWindow: function(direction) {
				if(this._suppress_scroll_update || this.editing) return;
				this.scroll_paused = true;
				this.update_pause_state();
				const anchor = window.pageYOffset > 0 && this.scrollAnchor();
				if(!anchor) {
					this.seekWindow();
					return;
				}
				const bounds = this._messageRows.getBoundingClientRect();
				const distance = direction < 0 ? bounds.top : window.innerHeight - bounds.bottom;
				const step = Math.floor(this.showingnum / 2) + Math.max(0, Math.ceil(distance / this.rowHeight));
				const end = this.visibleEnd + direction * step;
				this.windowEnd = Math.min(this.rowCount, Math.max(this.windowSize, end));
				this.restoreAnchor(anchor);
			},
			checkHistoryGaps: function() {
				clearTimeout(this._seekTimer);
				if(!this.olderCount || this.visibleStart >= this.historyIndex.length || this.pending_main_request_id ||
					this.historyError || this.noOlderMatches || this.editing || window.innerHeight <= 1) return;
				const margin = this.paused && !this.current_categories.length ? 150 : 0;
				const top = document.getElementById('topmenu').offsetHeight;
				let target;
				let best = -margin;
				for(const gap of this._messageRows.querySelectorAll('[data-history-offset]')) {
					const box = gap.getBoundingClientRect();
					const overlap = Math.min(box.bottom, window.innerHeight) - Math.max(box.top, top);
					if(overlap > best) {
						target = Number(gap.dataset.historyOffset);
						best = overlap;
					}
				}
				if(target === undefined) return;
				const delay = Math.max(60, (this._nextHistoryRead || 0) - Date.now());
				this._seekTimer = setTimeout(() => this.loadHistoryPage(target), delay);
			},
			loadHistoryPage: function(offset) {
				if(this.pending_main_request_id || this.editing || this.historyPages.has(offset)) return;
				this._nextHistoryRead = Date.now() + 350;
				this.request_main_history(this.active_round_id, this.beforeId, offset);
			},
			showOlder: function() {
				if(this.hasOlder && !this.pending_main_request_id) {
					this.scroll_paused = true;
					this.update_pause_state();
					this.request_main_history(this.active_round_id, this.beforeId);
				}
			},
			startSession: function() {
				if(this.main_request_counter) this.reset_chat_log();
				clearTimeout(this._overviewTimer);
				clearTimeout(this._exportTimer);
				this.pending_chatlog_exports = {};
				clearTimeout(this._nextTransfer);
				this.autolog.running = false;
				this.autolog.pendingRequestId = '';
				this.autolog.current = null;
				this.autolog.status = '';
				this.autolog.error = '';
				this.autolog.lastFilename = '';
				this.active_round_id = '';
				this.round_overview.loaded = false;
				this.round_overview.loading = false;
				this.round_overview.requestId = '';
				this.editing = false;
				this.resume_autoscroll();
				this.round_overview.options = [];
				this.close_history_viewer();
				this.close_round_selector();
				this.request_main_history('', '');
			},
			request_main_history: function(roundId, beforeId, offset) {
				this.pending_main_round_id = roundId;
				this._pendingOffset = offset;
				// RS Add Start: Prevent chat clear (Lira, January 2026)
				this.main_request_counter += 1;
				let requestId = 'main-' + this.main_request_counter + '-' + Date.now();
				this.pending_main_request_id = requestId;
				// RS Add End
				this.historyBusy = !!beforeId;
				this.noOlderMatches = !!beforeId && (this.noOlderMatches || !!this.historyError);
				this.historyError = '';
				clearTimeout(this._mainTimer);
				this._mainTimer = setTimeout(() => {
					if(this.pending_main_request_id !== requestId) return;
					this.pending_main_request_id = ''; // RS Add Start: Prevent chat clear (Lira, January 2026)
					this.historyBusy = false;
					this.historyError = beforeId ? 'Could not load older messages. Try again.' : 'Could not restore chat. Please reload VChat.';
				}, 15000);
				if(!beforeId) {
					// Send the showingnum back to byond
					push_Topic('done_loading&param[request_id]=' + requestId + '&showingnum=' + this.showingnum);
					return;
				}
				const payload = {
					round_id: roundId,
					source: 'main',
					before_id: beforeId,
					offset,
					request_id: requestId // RS Add: Prevent chat clear (Lira, January 2026)
				};
				push_Topic("request_history&request_id=" + requestId + "&param[data]=" + encodeURIComponent(JSON.stringify(payload)));
			},
			load_main_history: function(event) {
				// RS Edit Start: Prevent chat clear (Lira, January 2026)
				const entries = event.messages;
				if(!Array.isArray(entries)) {
					this.internal_message("Unable to load chat history.");
					return;
				}
				// RS Edit End
				const initial = !this.pending_main_round_id;
				this.active_round_id = this.resolve_event_round(event);
				const batch = entries.map(entry => this.prepareMessage(entry.content, entry.worldtime));
				if(this._pendingOffset !== undefined) {
					this.cacheHistoryPage(this._pendingOffset, batch);
					return;
				}
				this.beforeId = entries.length ? entries[0].cursor_id : '';
				const count = Number(event.older_count);
				this.olderCount = this.beforeId && Number.isSafeInteger(count) && count > 0 ? count : 0;
				this.hasOlder = !!event.has_older && !this.olderCount;
				heightIndex = null;
				if(initial) {
					const recent = this.archived_messages.concat(this.messages);
					this.archived_messages.splice(0);
					this.filteredArchive.splice(0);
					this.messages.splice(0);
					batch.forEach(message => this.insertMessage(message));
					recent.forEach(message => this.insertMessage(message));
					this.resetWindowToLatest();
					return;
				}

				const matching = this.apply_filter(batch, this.current_categories);
				this.noOlderMatches = !matching.length && this.hasOlder;
				const anchor = this.scrollAnchor();
				this.archived_messages.unshift(...batch);
				if(this.current_categories.length) this.filteredArchive.unshift(...matching);
				if(this.paused) this.restoreAnchor(anchor);
			},
			cacheHistoryPage: function(offset, rows) {
				if(rows.length !== Math.min(this.showingnum, this.olderCount - offset)) {
					this.historyError = 'Chat history changed. Reload VChat to refresh it.';
					return;
				}
				const anchor = this.paused && (this.editing ? this._savedAnchor : this.scrollAnchor());
				const shown = this.apply_filter(rows, this.current_categories);
				const removed = rows.length - shown.length;
				const drag = this._scrollbarDrag;
				if(removed && this.paused && (anchor || !drag)) {
					const page = this.historyIndex.pages.find(entry => entry.offset === offset);
					const center = this.rowLayout.index.locate(window.pageYOffset + window.innerHeight / 2, this.rowCount);
					const target = anchor ? anchor.index : center;
					const shift = Math.min(removed, Math.max(0, target - page.start));
					if(this.editing && anchor) anchor.index -= shift;
					if(this.windowEnd !== null) this.windowEnd = Math.max(this.windowSize, this.visibleEnd - shift);
					if(!anchor && !this.editing && shift) window.scrollBy(0, -shift * this.rowHeight);
				}
				this.historyPages.set(offset, {rows, shown});
				this.noOlderMatches = !shown.length;
				if(drag) {
					if(removed) {
						drag.count -= removed;
						drag.position = 0;
					}
					this.seekWindow(anchor || null);
				} else if(!this.paused) this.schedule_autoscroll();
				else if(!anchor && !removed) this.seekWindow();
				else this.restoreAnchor(anchor);
			},
			resolve_event_round: function(event) {
				if(event.use_all_rounds === true || event.use_all_rounds === 'true' || event.use_all_rounds === 1)
					return 'all';
				if(typeof event.round_id === 'string' && event.round_id.length)
					return event.round_id;
				if(typeof event.current_round_id === 'string' && event.current_round_id.length)
					return event.current_round_id;
				return '';
			},
			// RS Add End
			apply_filter: function(messages, categories) {
				if(!categories.length) return messages;
				//For each message, try to find it's category in the categories we're showing
				return messages.filter(msg => categories.indexOf(msg.category) > -1); //Returns the position in the array, and -1 for not found
			},
			prepareMessage: function(content, time) {
				//IE doesn't support the 'class' syntactic sugar so we're left making our own object.
				const raw = typeof content === 'string' ? content : '';
				//Get a category
				const category = this.get_category(raw);
				content = this.linkify(raw);
				//Put it in unsorted blocks
				if(category === 'vc_unsorted') content = "<span class='unsorted'>" + content + "</span>";
				return {time: time || 0, category, content, raw, repeats: 1, id: ++vchat_state.lastId};
			},
			linkify: function(content) {
				if(!/https?:\/\//i.test(content)) return content;
				const doc = domparser.parseFromString(content, 'text/html');
				const walker = doc.createTreeWalker(doc.body, NodeFilter.SHOW_TEXT);
				const nodes = [];
				while(walker.nextNode()) nodes.push(walker.currentNode);
				const url = /(\b(https?):\/\/[-A-Z0-9+&@#/%?=~_|!:,.;]*[-A-Z0-9+&@#/%=~_|])/img; //Honestly good luck with this regex ~Gear
				nodes.forEach(node => {
					if(node.parentElement.closest('a,style,script,textarea')) return;
					const text = node.nodeValue;
					let offset = 0;
					text.replace(url, (link, match, protocol, index) => {
						const anchor = doc.createElement('a');
						anchor.href = link;
						anchor.textContent = link;
						node.before(text.slice(offset, index), anchor);
						offset = index + link.length;
						return link;
					});
					if(offset) node.nodeValue = text.slice(offset);
				});
				return doc.body.innerHTML;
			},
			insertMessage: function(newmessage) {
				//Try to crush it with one of the last few
				if(this.crushing && !newmessage.internal) {
					const start = Math.max(0, this.messages.length - this.crushing);
					for(let i = this.messages.length - 1; i >= start; i--) {
						const oldmessage = this.messages[i];
						if(oldmessage.raw === newmessage.raw && !oldmessage.internal) {
							newmessage.repeats += oldmessage.repeats;
							const height = this.rowHeights.get(oldmessage.id);
							if(height) this.rowHeights.set(newmessage.id, height);
							this.rowHeights.delete(oldmessage.id);
							this.messages.splice(i, 1);
						}
					}
				}
				if(this.paused && this.windowEnd === null && this.rowCount >= this.windowSize) {
					this.windowEnd = this.rowCount;
				}
				//Append to vue's messages
				this.messages.push(newmessage);
				this.attempt_archive();
			},
			//Push a new message into our array
			add_message: function(message) {
				const newmessage = this.prepareMessage(message.message, message.time);
				this.insertMessage(newmessage);
				//Unread indicator and insertion into current tab shown messages if sensible
				if(this.current_categories.length && this.current_categories.indexOf(newmessage.category) < 0) { //Not in the current categories
					this.unread_messages[newmessage.category] = (this.unread_messages[newmessage.category] || 0) + 1;
				} else { //Is in the current categories
					this.schedule_autoscroll(); // RS Add: Vue 3 Migration (Lira, January 2026)
				}
			},
			//Push an internally generated message into our array
			internal_message: function(message) {
				const last = this.messages[this.messages.length - 1];
				this.insertMessage({
					time: last ? last.time + 1 : 0,
					category: "vc_system",
					content: "<span class='notice'>[VChat Internal] " + message + "</span>",
					internal: true, repeats: 1, id: ++vchat_state.lastId
				});
				this.schedule_autoscroll(); // RS Add: Vue 3 Migration (Lira, January 2026)
			},
			// RS Edit: Updated for new features (Lira, September 2025)
			on_mouseup: function(event) {
				// Focus map window on mouseup so hotkeys work.  Exception for if they highlighted text or clicked an input.
				if(event.button !== 0 || !this.canFocusMap || this._scrollbarDrag || window.getSelection()?.isCollapsed === false) return;
				const target = event.target;
				if(!(target instanceof Element) || target.isContentEditable ||
					target.closest('a[href], button, input, label, textarea, select, option')) return;

				focusMapWindow();
				if(navigator.userAgent.indexOf("Trident") >= 0){
					// Okay focusing map window appears to prevent click event from being fired.  So lets do it ourselves.
					event.preventDefault();
					target.click();
				}
			},
			click_message: function(event) {
				let ele = event.target.closest("a[href]");
				if(ele) {
					event.stopPropagation();
					event.preventDefault ? event.preventDefault() : (event.returnValue = false); //The second one is the weird IE method.

					let href = ele.getAttribute('href'); // Gets actual href without transformation into fully qualified URL

					if (href[0] == '?' || (href.length >= 8 && href.substring(0,8) == "byond://")) {
						window.location = href; //Internal byond link
					} else { //It's an external link
						window.location = "byond://?action=openLink&link="+encodeURIComponent(href);
					}
				}
			},
			//Derive a vchat category based on css classes
			get_category: function(message) {
				if(!vchat_state.ready) {
					push_Topic('not_ready');
					return;
				}

				if(!/<span\b/i.test(message)) return "vc_unsorted";
				let doc = domparser.parseFromString(message, 'text/html');
				let evaluating = doc.querySelector('span');

				let category = "vc_unsorted"; //What we use if the classes aren't anything we know.
				if(!evaluating) return category;
				this.type_table.find( function(type) {
					if(evaluating.matches(type.matches)) {
						category = type.becomes;
						return true;
					}
				});

				return category;
			},
			// RS Add Start: Logging Enhancements (Lira, June 2026)
			start_autolog_download: function() {
				if(this.autolog.running || Object.keys(this.pending_chatlog_exports).length) {
					return;
				}
				if(!storage_system) {
					this.autolog.error = "Unable to track saved rounds because VChat storage is unavailable.";
					this.autolog.status = '';
					return;
				}
				if(this.round_overview.loading) {
					this.autolog.error = '';
					this.autolog.status = "Round list is still loading.";
					return;
				}
				if(!this.round_overview.loaded) {
					this.autolog.error = '';
					this.autolog.status = "Loading round list. Try again once it finishes.";
					this.request_round_overview();
					return;
				}

				this.load_autolog_saved_rounds();
				let queue = this.get_unsaved_completed_round_options();
				this.autolog.error = '';
				this.autolog.lastFilename = '';
				this.autolog.queue = queue.slice();
				this.autolog.total = queue.length;
				this.autolog.completed = 0;
				this.autolog.failed = 0;
				this.autolog.skipped = this.get_completed_round_options().length - queue.length;
				this.autolog.current = null;
				this.autolog.pendingRequestId = '';

				if(!queue.length) {
					this.autolog.status = this.autolog.skipped ? "All retained completed rounds are already marked saved." : "No completed rounds are currently retained.";
					return;
				}

				this.autolog.running = true;
				this.autolog.status = "Starting download batch...";
				this.start_next_autolog_export();
			},
			start_next_autolog_export: function() {
				if(!this.autolog.running) {
					return;
				}
				if(!this.autolog.queue.length) {
					this.finish_autolog_batch();
					return;
				}

				let option = this.autolog.queue.shift();
				if(!option || !option.id) {
					this.start_next_autolog_export();
					return;
				}

				this.autolog.current = option;
				this.autolog_request_counter += 1;
				let requestId = "autolog-" + this.autolog_request_counter + "-" + Date.now();
				this.autolog.pendingRequestId = requestId;
				this.autolog.status = "Downloading " + (option.startDisplay || option.id) + "...";
				this.autolog.error = '';

				this.watchTransfer(requestId);
				if(!requestChatlogSave('', [], option.id, requestId, true)) {
					clearTimeout(this._exportTimer);
					this.autolog.failed += 1;
					this.autolog.error = "Unable to request export for " + option.id + ".";
					this.autolog.pendingRequestId = '';
					this.autolog.current = null;
					this._nextTransfer = setTimeout(this.start_next_autolog_export.bind(this), 500);
				}
			},
			savedRoundStatus: function(count) {
				return "Marked " + count + (count === 1 ? " round" : " rounds") + " as saved.";
			},
			finish_autolog_batch: function() {
				this.autolog.running = false;
				this.autolog.current = null;
				this.autolog.pendingRequestId = '';
				this.autolog.status = this.savedRoundStatus(this.autolog.completed);
				if(this.autolog.failed) {
					this.autolog.status += " " + this.autolog.failed + " failed.";
				}
			},
			watchTransfer: function(requestId) {
				this._exportTimer = setTimeout(() => {
					this.receive_chatlog_export_result({request_id: requestId, ok: false, error: 'Transfer timed out. Please retry.'});
				}, 120000);
			},
			receive_chatlog_export_result: function(event) {
				if(!event || typeof event !== 'object') {
					return;
				}
				let requestId = typeof event.request_id === 'string' ? event.request_id : '';
				if(!requestId) {
					return;
				}

				let ok = event.ok === true || event.ok === 'true' || event.ok === 1 || event.ok === '1';
				let pendingChatlog = this.pending_chatlog_exports ? this.pending_chatlog_exports[requestId] : null;
				const filename = typeof event.filename === 'string' ? event.filename : '';
				if(pendingChatlog) {
					clearTimeout(this._exportTimer);
					delete this.pending_chatlog_exports[requestId];
					this.autolog.error = ok ? '' : event.error || 'Unable to export round.';
					this.autolog.status = ok ? 'Transfer requested.' : '';
					this.autolog.lastFilename = filename;
					if(ok && pendingChatlog.rounds.length) {
						this.markRoundsSaved(pendingChatlog.rounds, filename);
						this.autolog.status = this.savedRoundStatus(pendingChatlog.rounds.length);
					}
					return;
				}

				if(requestId !== this.autolog.pendingRequestId) return;
				clearTimeout(this._exportTimer);
				let current = this.autolog.current;
				if(ok && current) {
					this.markRoundsSaved([current], filename);
					this.autolog.completed += 1;
					this.autolog.lastFilename = filename;
					this.autolog.error = '';
				} else {
					this.autolog.failed += 1;
					this.autolog.error = typeof event.error === 'string' && event.error.length ? event.error : "Unable to export round.";
				}

				this.autolog.current = null;
				this.autolog.pendingRequestId = '';
				this._nextTransfer = setTimeout(this.start_next_autolog_export.bind(this), event.retryAfter || 750);
			},
			// RS Add End
			save_chatlog: function() {
				//RS Edit Start: Adjusted for enhanced save system (Lira, September 2025)
				const categories = Array.isArray(this.current_categories) ? this.current_categories.slice() : [];
				const fileprefix = "log";
				const extension = ".html";
				const now = new Date();
				//RS Edit End
				let hours = String(now.getHours());
				if(hours.length < 2) {
					hours = "0" + hours;
				}
				let minutes = String(now.getMinutes());
				if(minutes.length < 2) {
					minutes = "0" + minutes;
				}
				let dayofmonth = String(now.getDate());
				if(dayofmonth.length < 2) {
					dayofmonth = "0" + dayofmonth;
				}
				let month = String(now.getMonth()+1); //0-11
				if(month.length < 2) {
					month = "0" + month;
				}
				let year = String(now.getFullYear());
				let datesegment = " "+year+"-"+month+"-"+dayofmonth+" ("+hours+" "+minutes+")";
				let filename = fileprefix+datesegment+extension;

				this.prepare_chatlog_export(categories, filename); // RS Add: Call export (Lira, September 2025)
			},
			// RS Add Start: Logging support (Lira, September 2025)
			prepare_chatlog_export: function(categories, filename) {
				this.pending_chatlog = {
					categories: Array.isArray(categories) ? categories.slice() : [],
					filename: filename
				};
				this.round_selector.visible = true;
				this.round_selector.loading = true;
				this.round_selector.error = '';
				this.round_selector.options = [];
				this.round_selector.totalMessages = 0;
				this.round_selector.roundTotal = 0;
				this.round_selector.currentOption = null;
				this.request_round_overview();
			},
			// Process the server's saved round list and refresh selectors
			receive_round_list: function(event) {
				if(!event || !event.request_id || event.request_id !== this.round_overview.requestId) return;
				this.round_overview.requestId = '';
				this.round_overview.loading = false;
				let totalMessages = 0;
				if(typeof event.total_messages === 'number') {
					totalMessages = event.total_messages;
				} else if(typeof event.total_messages === 'string') {
					let parsedTotal = parseInt(event.total_messages, 10);
					totalMessages = isNaN(parsedTotal) ? 0 : parsedTotal;
				}

				let roundOptions = [];
				if(Array.isArray(event.rounds)) {
					roundOptions = event.rounds.map(function(entry) {
						if(!entry || typeof entry !== 'object') {
							return null;
						}
						let roundId = typeof entry.id === 'string' ? entry.id : '';
						let messageCount = entry.message_count;
						if(typeof messageCount === 'string') {
							messageCount = parseInt(messageCount, 10);
						}
						if(!isFinite(messageCount)) {
							messageCount = 0;
						}
						messageCount = Math.max(messageCount, 0);
						let startDisplay = typeof entry.start_display === 'string' && entry.start_display.length ? entry.start_display : null;
						let endDisplay = typeof entry.end_display === 'string' && entry.end_display.length ? entry.end_display : null;
						let isCurrent = entry.is_current === true || entry.is_current === 'true' || entry.is_current === 1;
						if(!isCurrent && typeof event.current_round_id === 'string' && roundId === event.current_round_id) {
							isCurrent = true;
						}
						let isOpen = entry.is_open === true || entry.is_open === 'true' || entry.is_open === 1;
						return {
							id: roundId,
							messageCount: messageCount,
							startDisplay: startDisplay,
							endDisplay: endDisplay,
							isCurrent: isCurrent,
							isOpen: isOpen
						};
					}).filter(function(option) { return option && option.id; });
				}

				this.round_overview.options = roundOptions;
				this.round_overview.totalMessages = totalMessages;
				this.round_overview.currentRoundId = typeof event.current_round_id === 'string' ? event.current_round_id : '';
				this.round_overview.error = typeof event.error === 'string' ? event.error : '';
				this.round_overview.loaded = !this.round_overview.error;
				clearTimeout(this._overviewTimer);

				if(this.round_selector.visible) {
					this.round_selector.loading = false;
					this.round_selector.error = '';
					this.round_selector.options = roundOptions;
					this.round_selector.currentOption = roundOptions.find(function(option) { return option && option.isCurrent; }) || null;
					this.round_selector.roundTotal = roundOptions.length;
					this.round_selector.totalMessages = totalMessages;
					if(this.round_overview.error) {
						this.round_selector.error = this.round_overview.error;
					} else if(!roundOptions.length) {
						this.round_selector.error = 'No saved rounds were found. You can still export the current round or enter an ID manually.';
					}
				}

				if(this.history_viewer.visible) {
					this.history_viewer.roundsLoading = false;
					this.history_viewer.roundLabel = this.resolve_history_round_label(this.history_viewer.roundId, this.history_viewer.resolvedRoundId);
				}
			},
			// Request an updated list of rounds the client can browse/export
			request_round_overview: function() {
				if(this.round_overview.loading) return;
				this.round_overview.loading = true;
				const requestId = 'overview-' + (++this.main_request_counter) + '-' + Date.now();
				this.round_overview.requestId = requestId;
				this._overviewTimer = setTimeout(() => {
					this.receive_round_list({request_id: requestId, error: 'Unable to load saved rounds. Please try again.'});
				}, 15000);
				this.round_overview.error = '';
				push_Topic("request_rounds&request_id=" + requestId);
			},
			// Show the history viewer dialog and kick off initial data loads
			open_history_viewer: function() {
				if(this.history_viewer.visible)
					return;

				this.history_viewer.visible = true;
				this.history_viewer.loading = true;
				this.history_viewer.error = '';
				this.history_viewer.messages = [];
				this.history_viewer.roundLabel = '';
				this.history_viewer.roundId = '';
				this.history_viewer.requestedRound = '';
				this.history_viewer.messageCount = 0;
				this.history_viewer.roundsLoading = !this.round_overview.loaded;
				this.history_viewer.resolvedRoundId = '';

				if(!this.round_overview.loaded) this.request_round_overview();
				this.request_round_history('', 'viewer');
			},
			// Hide the history viewer and reset its state
			close_history_viewer: function() {
				clearTimeout(this._viewerTimer);
				this.history_viewer.requestId = '';
				this.history_viewer.visible = false;
				this.history_viewer.loading = false;
				this.history_viewer.error = '';
				this.history_viewer.messages = [];
				this.history_viewer.roundId = '';
				this.history_viewer.roundLabel = '';
				this.history_viewer.requestedRound = '';
				this.history_viewer.messageCount = 0;
				this.history_viewer.roundsLoading = false;
				this.history_viewer.resolvedRoundId = '';
			},
			// Switch the active round being inspected in the history modal
			change_history_round: function(event) {
				let selected = '';
				if(event && event.target) {
					selected = event.target.value;
				}
				this.history_viewer.roundId = selected;
				this.request_round_history(selected, 'viewer');
			},
			// Ask the server for chat messages tied to a specific round or all rounds
			request_round_history: function(roundId, source, direction) {
				const viewer = this.history_viewer;
				const targetRound = typeof roundId === 'string' ? roundId : '';
				const requestId = 'viewer-' + (++this.main_request_counter) + '-' + Date.now();
				const payload = {round_id: targetRound, source, request_id: requestId};
				if(direction && viewer.messages.length) {
					if(direction < 0) payload.before_id = viewer.messages[0].cursor;
					else payload.after_id = viewer.messages[viewer.messages.length - 1].cursor;
				} else {
					viewer.messages = [];
					viewer.messageCount = 0;
					viewer.hasOlder = viewer.hasNewer = false;
				}
				viewer.requestedRound = targetRound;
				viewer.requestId = requestId;
				viewer.loading = true;
				viewer.error = '';
				clearTimeout(this._viewerTimer);
				this._viewerTimer = setTimeout(() => {
					if(viewer.requestId !== requestId) return;
					viewer.requestId = '';
					viewer.loading = false;
					viewer.error = 'History request timed out. Please retry.';
				}, 15000);
				push_Topic("request_history&request_id=" + requestId + "&param[data]=" + encodeURIComponent(JSON.stringify(payload)));
			},
			retryNotice: function(event) {
				const requestId = event.request_id;
				const error = 'Too many chat requests. Wait a few seconds and try again.';
				if(event.action === 'save_chatlog') {
					this.receive_chatlog_export_result({request_id: requestId, ok: false, error, retryAfter: 3100});
				} else if(event.action === 'request_rounds') {
					this.receive_round_list({request_id: requestId, error});
				} else if(event.action === 'request_history') {
					const main = requestId === this.pending_main_request_id;
					this.receive_round_history({request_id: requestId, source: main ? 'main' : 'viewer', round_id: this.active_round_id, error});
				} else {
					this.internal_message(error);
				}
			},
			// Handle round history payloads and feed the viewer or main log
			receive_round_history: function(event) {
				if(!event || !event.request_id) return;
				const normalizedResponse = this.resolve_event_round(event);
				if(event.source === 'main') {
					// RS Add Start: Prevent chat clear (Lira, January 2026)
					if(event.request_id !== this.pending_main_request_id) return;
					if(this.pending_main_round_id && normalizedResponse !== this.pending_main_round_id) return;
					// RS Add End
					clearTimeout(this._mainTimer);
					this.historyBusy = false;
					this.pending_main_request_id = ''; // RS Add: Prevent chat clear (Lira, January 2026)
					// RS Add Start: Prevent chat clear (Lira, January 2026)
					if(event.error || !Array.isArray(event.messages)) {
						this.historyError = event.error || 'Unable to load chat history.';
						return;
					}
					// RS Add End
					this.load_main_history(event);
					this.pending_main_round_id = '';
					return;
				}

				const viewer = this.history_viewer;
				if(!viewer.visible || event.source !== 'viewer' || event.request_id !== viewer.requestId) return;
				const expected = viewer.requestedRound;
				if(!event.error && normalizedResponse !== (expected || event.current_round_id)) return;
				clearTimeout(this._viewerTimer);
				viewer.requestId = '';
				viewer.loading = false;
				if(event.error || !Array.isArray(event.messages)) {
					viewer.error = event.error || 'Unable to load chat history.';
					return;
				}
				viewer.hasOlder = !!event.has_older;
				viewer.hasNewer = !!event.has_newer;
				viewer.roundId = expected;
				viewer.resolvedRoundId = normalizedResponse || '';

				let historyMessages = [];
				if(Array.isArray(event.messages)) {
					// Capture our Vue instance for use inside the map callback
					let self = this;
					historyMessages = event.messages.map(function(entry, index) {
						if(!entry || typeof entry !== 'object') {
							return null;
						}
						let content = typeof entry.content === 'string' ? entry.content : '';
						let loggedAt = entry.logged_at;
						if(typeof loggedAt === 'string') {
							let parsed = parseInt(loggedAt, 10);
							loggedAt = isNaN(parsed) ? 0 : parsed;
						}
						if(!isFinite(loggedAt)) {
							loggedAt = 0;
						}
						let worldtime = entry.worldtime;
						if(typeof worldtime === 'string') {
							let parsedWorld = parseInt(worldtime, 10);
							worldtime = isNaN(parsedWorld) ? 0 : parsedWorld;
						}
						if(!isFinite(worldtime)) {
							worldtime = 0;
						}
						// Resolve the same category flags used in live chat for consistent filtering
						let category = 'vc_unsorted';
						if(content) {
							let derivedCategory = self.get_category(content);
							if(typeof derivedCategory === 'string' && derivedCategory.length) {
								category = derivedCategory;
							}
						}
						return {
							id: index + 1,
							cursor: entry.cursor_id,
							content: self.linkify(content),
							loggedAt: loggedAt,
							worldtime: worldtime,
							category: category
						};
					}).filter(function(item) { return item !== null; });
				}

				let messageCount = 0;
				if(typeof event.message_count === 'number') {
					messageCount = event.message_count;
				} else if(typeof event.message_count === 'string') {
					let parsedCount = parseInt(event.message_count, 10);
					messageCount = isNaN(parsedCount) ? historyMessages.length : parsedCount;
				} else {
					messageCount = historyMessages.length;
				}

					this.history_viewer.messages = historyMessages;
					this.$nextTick(() => {
						if(this.$refs.viewerContent) this.$refs.viewerContent.scrollTop = 0;
					});
					this.history_viewer.messageCount = messageCount;
					this.history_viewer.roundLabel = this.resolve_history_round_label(expected, normalizedResponse);
					this.history_viewer.error = '';
			},
			// Create a label for the round currently being viewed
			resolve_history_round_label: function(roundId, fallbackRoundId) {
				if(roundId === 'all' || fallbackRoundId === 'all') {
					return 'All saved rounds';
				}
				let candidate = roundId;
				if((!candidate || candidate === '') && fallbackRoundId) {
					candidate = fallbackRoundId;
				}
				if(!candidate) {
					let currentId = this.round_overview.currentRoundId;
					if(currentId) {
						let currentMatch = this.round_overview.options.find(function(option) {
							return option && option.id === currentId;
						});
						if(currentMatch) {
							if(currentMatch.startDisplay && currentMatch.startDisplay.length) {
								return currentMatch.startDisplay;
							}
							return currentMatch.id;
						}
					}
					return 'Current round';
				}
				let match = this.round_overview.options.find(function(option) {
					return option && option.id === candidate;
				});
				if(match) {
					if(match.startDisplay && match.startDisplay.length) {
						return match.startDisplay;
					}
					return match.id;
				}
				return candidate;
			},
			//Export using one of the explicit round buttons in the selector
			select_round_option: function(option) {
				if(!option) {
					return;
				}
				let roundValue = option.use_all ? 'all' : option.id;
				if(!roundValue && roundValue !== '') {
					roundValue = '';
				}
				if(this.complete_chatlog_save(roundValue)) {
					this.close_round_selector();
				}
			},
			//Shortcut export helper for the currently running round
			select_current_round: function() {
				if(this.complete_chatlog_save('')) {
					this.close_round_selector();
				}
			},
			//Shortcut export helper that bundles every stored round
			select_all_rounds: function() {
				if(this.complete_chatlog_save('all')) {
					this.close_round_selector();
				}
			},
			//Perform the chatlog export locally if the server cannot handle it
			complete_chatlog_save: function(roundId) {
				if(!this.pending_chatlog) {
					return false;
				}
				const categories = Array.isArray(this.pending_chatlog.categories) ? this.pending_chatlog.categories.slice() : [];
				const filename = this.pending_chatlog.filename;
				let exportRound = typeof roundId === 'string' ? roundId : '';
				// RS Add Start: Logging support (Lira, June 2026)
				if(this.autolog.running || Object.keys(this.pending_chatlog_exports).length) return false;
				const rounds = categories.length ? [] : this.get_completed_round_options().filter(
					option => exportRound === 'all' || option.id === exportRound
				);
				const requestId = "chatlog-" + (++this.chatlog_export_counter) + "-" + Date.now();
				this.pending_chatlog_exports[requestId] = {rounds};
				// RS Add End

				if(requestChatlogSave(filename, categories, exportRound, requestId, false)) { // RS Edit: Logging support (Lira, June 2026)
					this.watchTransfer(requestId);
					return true;
				}
				// RS Add: Logging support (Lira, June 2026)
				if(requestId && this.pending_chatlog_exports[requestId]) {
					delete this.pending_chatlog_exports[requestId];
				}

				if(this.olderCount || this.hasOlder || this.pending_main_request_id || this.historyError || (exportRound && exportRound !== this.active_round_id)) {
					this.round_selector.error = 'Could not request a complete log. Please try again.';
					return false;
				}
				let textToSave = "<html><head><style>"+this.ext_styles+"</style></head><body>";
				const cats = categories;
				let messagesToSave = this.archived_messages.concat(this.messages);

				messagesToSave.forEach( function(message) {
					if(cats.length === 0 || (cats.indexOf(message.category) >= 0)) { //only in the active tab
						textToSave += message.content;
						if(message.repeats > 1) {
							textToSave += "(x"+message.repeats+")";
						}
						textToSave += "<br>\n";
					}
				});
				textToSave += "</body></html>";

				let blob = new Blob([textToSave], {type: 'text/html;charset=utf8;'});
				downloadBlob(blob, filename);
				return true;
			},
			//Close the round selector without exporting anything
			cancel_round_selection: function() {
				this.close_round_selector();
			},
			//Tear down the selector UI and optionally clear the pending export payload
			close_round_selector: function(resetPending) {
				if(typeof resetPending === 'undefined') {
					resetPending = true;
				}
				this.round_selector.visible = false;
				this.round_selector.loading = false;
				this.round_selector.options = [];
				this.round_selector.error = '';
				this.round_selector.totalMessages = 0;
				this.round_selector.roundTotal = 0;
				this.round_selector.currentOption = null;
				if(resetPending) {
					this.pending_chatlog = null;
				}
			},
			//RS Add End
			do_latency_test: function() {
				send_latency_check();
			},
			// RS Add: Reset font (Lira, September 2025)
			reset_fontfamily: function() {
				this.fontfamily = this.fontfamily_default;
			},
			blur_this: function(event) {
				event.target.blur();
			}
		}
	});

	app.directive('chat-height', {
		mounted(row, {instance}) {
			instance._chatObserver?.observe(row);
		},
		beforeUnmount(row, {instance}) {
			instance._chatObserver?.unobserve(row);
		}
	});
	vueapp = app.mount('#app'); // RS Add: Vue 3 Migration (Lira, January 2026)
}

/***********
*
* Actual Methods
*
************/
function check_ping() {
	let time_ago = Date.now() - vchat_state.lastPingReceived;
	if(time_ago > vchat_opts.msBeforeDropped)
		vueapp.reconnecting = true;
}

//Send a 'ping' to byond
// RS Edit: VChat Performance and History (Lira, December 2026)
function send_latency_check() {
	if(vchat_state.latency_sent)
			return;

	vchat_state.latency_sent = Date.now();
	vueapp.latency = "?";
	push_Topic("ping");
	setTimeout(function() {
		if(vueapp.latency === "?") {
			vueapp.latency = -1;
		}
	}, 1000); // 1 second to reply otherwise we mark it as bad
	setTimeout(function() {
		vchat_state.latency_sent = 0;
		vueapp.latency = 0;
	}, 5000); //5 seconds to display ping time overall
}

function get_latency_check() {
	if(!vchat_state.latency_sent) {
		return; //Too late
	}

	vueapp.latency = Date.now() - vchat_state.latency_sent;
}

//We accept double-url-encoded JSON strings because Byond is garbage and UTF-8 encoded url_encode() text has crazy garbage in it.
function byondDecode(message) {

	//Byond encodes spaces as pluses?! This is 1998 I guess.
	message = message.replace(/\+/g, "%20");
	try {
		message = decodeURIComponent(message);
	} catch (err) {
		message = unescape(message+JSON.stringify(err));
	}
	return JSON.parse(message);
}

//This is the function byond actually communicates with using byond's client << output() method.
/* eslint-disable-next-line no-unused-vars */ // Called directly by byond
function putmessage(messages) {
	messages = byondDecode(messages);
	if (Array.isArray(messages)) {
		messages.forEach(function(message) {
			vueapp.add_message(message);
		});
	} else if (typeof messages === 'object') {
		vueapp.add_message(messages);
	}
}

//Send an internal message generated in the javascript
function system_message(message) {
	vueapp.internal_message(message);
}

//This is the other direction of communication, to push a Topic message back
function push_Topic(topic_uri) {
	window.location = '?_src_=chat&proc=' + topic_uri; //Yes that's really how it works.
}

//Tells byond client to focus the main map window.
function focusMapWindow() {
	window.location = 'byond://winset?mapwindow.map.focus=true';
}

//Debug event
function send_debug(message) {
	push_Topic("debug&param[message]="+encodeURIComponent(message));
}

//A side-channel to send events over that aren't just chat messages, if necessary.
/* eslint-disable-next-line no-unused-vars */ // Called directly by byond
function get_event(event) {
	if(!vchat_state.ready) {
		push_Topic("not_ready");
		return;
	}

	let parsed_event = {evttype: 'internal_error', event: event};
	parsed_event = byondDecode(event);

	switch(parsed_event.evttype) {
		//We didn't parse it very well
		case 'internal_error':
			system_message("Event parse error: " + event);
			break;

		//They provided byond data.
		case 'byond_player':
			send_client_data();
			vueapp.is_admin = (parsed_event.admin === 'true');
			vchat_state.byond_ip = parsed_event.address;
			vchat_state.byond_cid = parsed_event.cid;
			vchat_state.byond_ckey = parsed_event.ckey;
			set_storage("ip",vchat_state.byond_ip);
			set_storage("cid",vchat_state.byond_cid);
			set_storage("ckey",vchat_state.byond_ckey);
			// RS Add: Logging support (Lira, June 2026)
			if(vueapp && typeof vueapp.load_autolog_saved_rounds === 'function') {
				vueapp.load_autolog_saved_rounds();
			}
			break;

		//Just a ping.
		case 'keepalive':
			vchat_state.lastPingReceived = Date.now();
			vueapp.reconnecting = false;
			break;

		//Response to a latency test.
		case 'pong':
			get_latency_check();
			break;

		//The server doesn't know if we're loaded or not (we bail above if we're not, so we must be).
		case 'availability':
			vueapp.startSession(); // RS Edit: VChat Performance and History (Lira, December 2026)
			break;

		// RS Add Start: VChat Performance and History (Lira, December 2026)
		case 'rate_limit':
			vueapp.retryNotice(parsed_event);
			break;
		// RS Add End

		// RS Add Start: Round list and history (Lira, September 2025)
		case 'round_list':
			if(vueapp && typeof vueapp.receive_round_list === 'function') {
				vueapp.receive_round_list(parsed_event);
			}
			break;

		case 'round_history':
			if(vueapp && typeof vueapp.receive_round_history === 'function') {
				vueapp.receive_round_history(parsed_event);
			}
			break;

		case 'chatlog_export_result':
			if(vueapp && typeof vueapp.receive_chatlog_export_result === 'function') {
				vueapp.receive_chatlog_export_result(parsed_event);
			}
			break;
		// RS Add End

		default:
			system_message("Didn't know what to do with event: " + event);
	}
}

//Send information retrieved from storage
function send_client_data() {
	let client_data = {
		ip: get_storage("ip"),
		cid: get_storage("cid"),
		ckey: get_storage("ckey")
	};
	push_Topic("ident&param[clientdata]="+JSON.stringify(client_data));
}

// The abstract methods.
// RS Edit: VChat Performance and History (Lira, December 2026)
function set_storage(key, value){
	if(!storage_system) return;
	try {
		storage_system.setItem(vchat_opts.cookiePrefix+key,value);
	} catch {
		storage_system = undefined;
		if(vueapp) vueapp.internal_message("Storage unavailable. Changes will only last for this session.");
	}
}

function get_storage(key, default_value){
	if(!storage_system) return default_value;
	let value = storage_system.getItem(vchat_opts.cookiePrefix+key);

	//localstorage only stores strings.
	if(value === "null" || value === null) {
		value = default_value;
	//Coerce bools back into their native forms
	} else if(value === "true") {
		value = true;
	} else if(value === "false") {
		value = false;
	//Coerce numbers back into numerical form
	} else if(!isNaN(value)) {
		value = +value;
	}
	return value;
}

function storageAvailable(type) {
	var storage;
	try {
		storage = window[type];
		var x = '__storage_test__';
		storage.setItem(x, x);
		storage.getItem(x);
		storage.removeItem(x);
		return true;
	}
	catch(e) {
		return e instanceof DOMException && (
			// everything except Firefox
			e.code === 22 ||
			// Firefox
			e.code === 1014 ||
			// test name field too, because code might not be present
			// everything except Firefox
			e.name === 'QuotaExceededError' ||
			// Firefox
			e.name === 'NS_ERROR_DOM_QUOTA_REACHED') &&
			// acknowledge QuotaExceededError only if there's something already stored
			(storage && storage.length !== 0);
	}
}

function downloadBlob(blob, fileName) {
	if (
		(navigator.userAgent.indexOf("Trident") >= 0)
		&& navigator.msSaveOrOpenBlob
	) {
		// For old IE/Trident browsers
		navigator.msSaveOrOpenBlob(blob, fileName);
	} else {
		// For modern browsers
		const url = URL.createObjectURL(blob);
		const a = document.createElement('a');
		a.href = url;
		a.download = fileName; // RS Edit: Cleanup (Lira, September 2025)
		// Append to document to work in Firefox
		document.body.appendChild(a); // RS Edit: Cleanup (Lira, September 2025)
		a.click(); // RS Edit: Cleanup (Lira, September 2025)
		// Clean up
		setTimeout(function() {
		document.body.removeChild(a);
		URL.revokeObjectURL(url);
		}, 0);
	}
}

//RS Add: Save chatlog (Lira, September 2025)
function requestChatlogSave(fileName, categories, roundId, requestId, autolog) {
	try {
		const payload = {
			filename: fileName,
			categories: Array.isArray(categories) ? categories : [],
			round_id: typeof roundId === 'string' ? roundId : ''
		};
		if(typeof requestId === 'string' && requestId.length) {
			payload.request_id = requestId;
		}
		if(autolog) {
			payload.autolog = true;
		}
		push_Topic("save_chatlog&request_id=" + requestId + "&param[data]=" + encodeURIComponent(JSON.stringify(payload)));
		return true;
	} catch (err) {
		console.error(err);
		return false;
	}
}
