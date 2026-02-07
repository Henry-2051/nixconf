{
    programs.kitty = {
        enable = true;
        extraConfig = ''

        # Kitty config file equivalent to your Alacritty setup

        # Colorscheme based on Flow | Alacritty
        # Reference: https://github.com/0xstepit/flow.nvim

        background          #1b2228
        foreground          #b3c1cc

        # Normal colors
        color0              #0d0d0d
        color1              #d98c93
        color2              #93d98c
        color3              #d9d28c
        color4              #8cb9d9
        color5              #ac8cd9
        color6              #8cd9d2
        color7              #f2f2f2

        # Bright colors
        color8              #0d0d0d
        color9              #d98c93
        color10             #93d98c
        color11             #d9d28c
        color12             #8cb9d9
        color13             #ac8cd9
        color14             #8cd9d2
        color15             #f2f2f2

        # Selection colors
        selection_background #ff007b
        selection_foreground #0d0d0d

        # Cursor colors
        cursor              #ff007b
        cursor_text_color   #0d0d0d

        # Search highlight colors
        active_border_color #ff007b

        # Font configuration
        font_family         Hasklug Nerd Font
        bold_font           auto
        italic_font         auto
        font_size           11.0

        # Ligature support
        enable_ligatures    true  # Enables ligature support

        # Window configuration
        background_opacity  0.85
        window_padding_width 4
        initial_window_width  119c
        initial_window_height 27c
        window_title        "Kitty"
        hide_window_decorations no  # Equivalent to "full" window decorations in Alacritty

        # Scrollback buffer
        scrollback_lines    10000
        scrollback_pager    cat
        scroll_speed        3

        # Keybindings
        map ctrl+shift+enter launch --cwd=current  # Spawn new instance, similar to Alacritty
        map ctrl+shift+c copy_to_clipboard
        map ctrl+shift+v paste_from_clipboard

        # Additional settings for images and advanced features
        # Enable image support in the terminal
        kitty +kitten icat

        # Cursor style and behavior
        cursor_shape_block
        cursor_blink no  # Static cursor by default, adjust if you prefer blinking


        # allow_window_title_change no
        # title "My Custom Terminal"

        # Indexed color example (similar to indexed_colors in Alacritty)
        # Customize the palette for specific indexed colors
        color93             #ac8cd9
        color198            #ff007b

        # Environment variables
        env LANG=en_US.UTF-8
        env LC_CTYPE=en_US.UTF-8

        enable_audio_bell no
        visual_bell no
    '';
    };
}
