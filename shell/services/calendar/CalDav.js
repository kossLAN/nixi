.pragma library

const xmlHeader = '<?xml version="1.0" encoding="utf-8"?>';
const namespaces = 'xmlns:d="DAV:" xmlns:c="urn:ietf:params:xml:ns:caldav" xmlns:a="http://apple.com/ns/ical/"';

function principalBody() {
    return `${xmlHeader}<d:propfind ${namespaces}>`
        + "<d:prop>"
        + "<d:current-user-principal/>"
        + "<d:resourcetype/>"
        + "<c:calendar-home-set/>"
        + "</d:prop>"
        + "</d:propfind>";
}

function homeSetBody() {
    return `${xmlHeader}<d:propfind ${namespaces}>`
        + "<d:prop>"
        + "<c:calendar-home-set/>"
        + "</d:prop>"
        + "</d:propfind>";
}

function calendarsBody() {
    return `${xmlHeader}<d:propfind ${namespaces}>`
        + "<d:prop>"
        + "<d:resourcetype/>"
        + "<d:displayname/>"
        + "<a:calendar-color/>"
        + "<c:supported-calendar-component-set/>"
        + "</d:prop>"
        + "</d:propfind>";
}

function eventsBody(start, end, expand) {
    const range = `start="${timestamp(start)}" end="${timestamp(end)}"`;
    const calendarData = expand
        ? `<c:calendar-data><c:expand ${range}/></c:calendar-data>`
        : "<c:calendar-data/>";

    return `${xmlHeader}<c:calendar-query ${namespaces}>`
        + `<d:prop>${calendarData}</d:prop>`
        + "<c:filter>"
        + '<c:comp-filter name="VCALENDAR">'
        + '<c:comp-filter name="VEVENT">'
        + `<c:time-range ${range}/>`
        + "</c:comp-filter>"
        + "</c:comp-filter>"
        + "</c:filter>"
        + "</c:calendar-query>";
}

function timestamp(date) {
    return date.toISOString().replace(/[-:]|\.\d+/g, "");
}

function origin(url) {
    return url.match(/^https?:\/\/[^\/?#]*/)[0];
}

function resolve(base, href) {
    if (/^https?:\/\//.test(href))
        return href;

    if (href.startsWith("/"))
        return origin(base) + href;

    return base.replace(/[^\/]*$/, "") + href;
}

function basename(href) {
    const segments = href.replace(/\/$/, "").split("/");

    return decodeURIComponent(segments[segments.length - 1]);
}
