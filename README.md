

[![1024x500-(feature-graphic).png](https://i.postimg.cc/6Q0KWCfB/1024x500-(feature-graphic).png)](https://postimg.cc/4Kmqw700)

# Citabac

--> Deployed on https://citabac.com and available on [Google Play Store](https://play.google.com/store/apps/details?id=com.citabac.app&hl=en)

Citabac is an app for highschool students in France who are studying for the Baccalaureat de Francais. 
It contributes to solving a recurring problem in our modern society: procrastination, made easier thanks to social media.

[![Screenshots-side-by-side.png](https://i.postimg.cc/X7YcvWKX/Screenshots-side-by-side.png)](https://postimg.cc/Z0Xyf1Mh)

The idea is simple yet innovative: instead of scrolling through reels on Instagram, scroll through quotes from famous French authors filtered by literary movement, thematic, author and most importantly the most relevant quotes for the Bac de Francais of 2027.

Users also have access to a thorough explanation of each citation (800+).

For example:
> **"La pensée est la seule chose au monde qui ne se partage pas sans s'accroître"** — Victor Hugo

**Explication:** "Cette citation de Victor Hugo souligne l'importance de la pensée individuelle et de l'expression libre. La pensée, en effet, est un bien qui ne se partage pas comme un objet matériel, mais qui se renforce et se développe lorsqu'elle est partagée et discutée. Cela signifie que la liberté d'expression et de pensée est essentielle pour que les idées puissent évoluer et s'enrichir."

[![209-1x-shots-so.png](https://i.postimg.cc/bJP1ffNc/209-1x-shots-so.png)](https://postimg.cc/bG6Z1Mt3)

## Tech Stack

- **Framework**: [Flutter](https://flutter.dev) (Dart) — targeting Android
- **Backend**: [Supabase](https://supabase.com) (PostgreSQL + REST API, Row Level Security enabled)
- **Fonts**: [Google Fonts](https://pub.dev/packages/google_fonts) — Playfair Display (headings) + Lora (body)
- **State management**: Native `ValueListenableBuilder` / `ValueNotifier`
- **Local storage**: `shared_preferences` (theme persistence)
- **Custom UI**: Flip-card citation reveal (`Matrix4` perspective transforms), shareable story-image generator for social sharing
- **Architecture**: Material 3, light/dark theming, service-layer pattern (`services/`) separating Supabase calls from UI (`screens/`)
