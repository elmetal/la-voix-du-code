import Ignite

// Ignite's default themes, without their stylesheets for code. `Assets/css/code.css` is used instead,
// because Ignite can only load the highlighter themes that come with it.

struct LightTheme: Theme {
    var colorScheme: ColorScheme { .light }
    var syntaxHighlighterTheme: HighlighterTheme { .none }
}

struct DarkTheme: Theme {
    var colorScheme: ColorScheme { .dark }
    var syntaxHighlighterTheme: HighlighterTheme { .none }
}
