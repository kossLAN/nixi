.pragma library

function parseEvents(text) {
    const lines = text.replace(/\r?\n[ \t]/g, "").split(/\r?\n/);
    const events = [];

    let depth = 0;
    let eventDepth = 0;
    let properties = null;

    for (const line of lines) {
        if (line.startsWith("BEGIN:")) {
            depth++;

            if (line === "BEGIN:VEVENT" && properties === null) {
                properties = {};
                eventDepth = depth;
            }

            continue;
        }

        if (line.startsWith("END:")) {
            if (properties !== null && depth === eventDepth) {
                const event = buildEvent(properties);

                if (event !== null)
                    events.push(event);

                properties = null;
            }

            depth--;
            continue;
        }

        if (properties === null || depth !== eventDepth)
            continue;

        const match = line.match(/^([^;:]+)(;[^:]*)?:(.*)$/);

        if (match === null)
            continue;

        properties[match[1].toUpperCase()] = {
            params: match[2] ?? "",
            value: match[3]
        };
    }

    return events;
}

function buildEvent(properties) {
    const dtstart = properties["DTSTART"];
    const dtend = properties["DTEND"];
    const duration = properties["DURATION"];
    const status = properties["STATUS"];

    if (dtstart === undefined || status?.value === "CANCELLED")
        return null;

    const start = parseDate(dtstart);
    let end;

    if (dtend !== undefined)
        end = parseDate(dtend).date;
    else if (duration !== undefined)
        end = new Date(start.date.getTime() + parseDuration(duration.value));
    else if (start.allDay)
        end = new Date(start.date.getFullYear(), start.date.getMonth(), start.date.getDate() + 1);
    else
        end = start.date;

    return {
        uid: textValue(properties["UID"]),
        recurrenceId: textValue(properties["RECURRENCE-ID"]),
        summary: textValue(properties["SUMMARY"]),
        start: start.date,
        end: end,
        allDay: start.allDay,
        recurring: properties["RRULE"] !== undefined || properties["RDATE"] !== undefined
    };
}

function textValue(property) {
    if (property === undefined)
        return "";

    return property.value.replace(/\\([\;,nN])/g, (match, char) => {
        if (char === "n" || char === "N")
            return "\n";

        return char;
    });
}

function parseDate(property) {
    const value = property.value;
    const year = parseInt(value.slice(0, 4));
    const month = parseInt(value.slice(4, 6)) - 1;
    const day = parseInt(value.slice(6, 8));

    if (value.length === 8 || property.params.includes("VALUE=DATE")) {
        return {
            date: new Date(year, month, day),
            allDay: true
        };
    }

    const hours = parseInt(value.slice(9, 11));
    const minutes = parseInt(value.slice(11, 13));
    const seconds = parseInt(value.slice(13, 15)) || 0;

    if (value.endsWith("Z")) {
        return {
            date: new Date(Date.UTC(year, month, day, hours, minutes, seconds)),
            allDay: false
        };
    }

    return {
        date: new Date(year, month, day, hours, minutes, seconds),
        allDay: false
    };
}

function parseDuration(value) {
    const match = value.match(/^(-)?P(?:(\d+)W)?(?:(\d+)D)?(?:T(?:(\d+)H)?(?:(\d+)M)?(?:(\d+)S)?)?$/);

    if (match === null)
        return 0;

    const weeks = parseInt(match[2] ?? "0");
    const days = parseInt(match[3] ?? "0");
    const hours = parseInt(match[4] ?? "0");
    const minutes = parseInt(match[5] ?? "0");
    const seconds = parseInt(match[6] ?? "0");
    const total = weeks * 604800 + days * 86400 + hours * 3600 + minutes * 60 + seconds;

    return (match[1] === "-" ? -1 : 1) * total * 1000;
}
