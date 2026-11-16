import Gio from 'gi://Gio';
import GLib from 'gi://GLib';
import Meta from 'gi://Meta';
import Shell from 'gi://Shell';

import * as Main from 'resource:///org/gnome/shell/ui/main.js';
import {Extension} from 'resource:///org/gnome/shell/extensions/extension.js';

const STEP = 5;
// Monitor OSD buttons can change brightness behind our back; re-read after idle.
const STALE_MS = 10000;
const KEYBINDING_SCHEMA = 'org.gnome.shell.keybindings';

function ddcutil(args) {
    const proc = Gio.Subprocess.new(['ddcutil', ...args],
        Gio.SubprocessFlags.STDOUT_PIPE | Gio.SubprocessFlags.STDERR_SILENCE);
    return new Promise((resolve, reject) => {
        proc.communicate_utf8_async(null, null, (p, res) => {
            try {
                const [, out] = p.communicate_utf8_finish(res);
                p.get_successful() ? resolve(out) : reject(new Error(`ddcutil ${args.join(' ')} failed`));
            } catch (e) {
                reject(e);
            }
        });
    });
}

// DP connectors expose the DDC-capable AUX bus as an i2c-N child dir; the
// `ddc` symlink can point at a different, non-working bus.
function busForConnector(connector) {
    const re = new RegExp(`^card\\d+-${connector}$`);
    const drm = Gio.File.new_for_path('/sys/class/drm');
    for (const info of drm.enumerate_children('standard::name', 0, null)) {
        if (!re.test(info.get_name()))
            continue;
        const dir = drm.get_child(info.get_name());
        for (const child of dir.enumerate_children('standard::name', 0, null)) {
            const m = child.get_name().match(/^i2c-(\d+)$/);
            if (m)
                return m[1];
        }
        const ddc = dir.get_child('ddc');
        if (ddc.query_exists(null))
            return GLib.path_get_basename(ddc.query_info('standard::symlink-target', 0, null).get_symlink_target()).replace('i2c-', '');
    }
    return null;
}

class DdcDisplay {
    constructor(bus) {
        this.bus = bus;
        this.value = null;
        this.max = 100;
        this._touched = 0;
        this._reading = null;
        this._writing = false;
        this._target = null;
    }

    async step(delta) {
        if (this.value === null || Date.now() - this._touched > STALE_MS)
            await this._read();
        this._touched = Date.now();
        this.value = Math.max(0, Math.min(this.max, this.value + delta));
        this._target = this.value;
        this._flush();
        return this.value / this.max;
    }

    _read() {
        this._reading ??= ddcutil(['--bus', this.bus, '--terse', 'getvcp', '10']).then(out => {
            const [, , , cur, max] = out.trim().split(/\s+/);
            this.value = Number(cur);
            this.max = Number(max) || 100;
        }).finally(() => {
            this._reading = null;
        });
        return this._reading;
    }

    // Serialize writes and coalesce rapid presses into the latest value.
    async _flush() {
        if (this._writing || this._target === null)
            return;
        const v = this._target;
        this._target = null;
        this._writing = true;
        try {
            await ddcutil(['--bus', this.bus, '--noverify', 'setvcp', '10', String(v)]);
        } catch (e) {
            console.warn(`[brightness-under-cursor] ${e.message}`);
        } finally {
            this._writing = false;
            this._flush();
        }
    }
}

export default class BrightnessUnderCursor extends Extension {
    enable() {
        this._ddc = new Map();
        this._icon = Gio.Icon.new_for_string('display-brightness-symbolic');
        global.backend.get_monitor_manager().connectObject('monitors-changed',
            () => this._ddc.clear(), this);
        this._rebind(dir => this._onKey(dir));
    }

    disable() {
        global.backend.get_monitor_manager().disconnectObject(this);
        const bm = Main.brightnessManager;
        this._rebind(dir => dir > 0 ? bm._screenBrightnessUp() : bm._screenBrightnessDown());
        this._ddc = null;
    }

    _rebind(handler) {
        for (const [name, dir] of [['screen-brightness-up', 1], ['screen-brightness-down', -1]]) {
            Main.wm.removeKeybinding(name);
            Main.wm.addKeybinding(name, new Gio.Settings({schema_id: KEYBINDING_SCHEMA}),
                Meta.KeyBindingFlags.NONE, Shell.ActionMode.ALL, () => handler(dir));
        }
    }

    _ddcFor(lm) {
        const connector = lm.get_monitors()[0]?.get_connector();
        if (!connector)
            return null;
        if (!this._ddc.has(connector)) {
            let bus = null;
            try {
                bus = busForConnector(connector);
            } catch (e) {
                console.warn(`[brightness-under-cursor] ${e.message}`);
            }
            this._ddc.set(connector, bus ? new DdcDisplay(bus) : null);
        }
        return this._ddc.get(connector);
    }

    async _onKey(dir) {
        const bm = Main.brightnessManager;
        const lm = global.backend.get_current_logical_monitor();

        if (lm && bm._monitorScales?.has(lm)) {
            dir > 0 ? bm._screenBrightnessUpCurrentMonitor() : bm._screenBrightnessDownCurrentMonitor();
            return;
        }

        const ddc = lm && this._ddcFor(lm);
        if (ddc) {
            try {
                const level = await ddc.step(dir * STEP);
                Main.osdWindowManager.showOne(lm.get_number(), this._icon, null, level);
                return;
            } catch (e) {
                console.warn(`[brightness-under-cursor] ${e.message}`);
            }
        }

        dir > 0 ? bm._screenBrightnessUp() : bm._screenBrightnessDown();
    }
}
