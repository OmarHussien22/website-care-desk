---
name: MedDesk website
description: One clinic visit, from booking to payment, told with the product's real screens.
colors:
  brand-navy: "#0F3A52"
  brand-navy-hover: "#0A2C3F"
  night: "#082231"
  on-night: "#BFD3DC"
  stage-booked: "#43268F"
  stage-confirmed: "#1A479E"
  stage-waiting: "#7D4A00"
  stage-with-doctor: "#075A70"
  stage-done: "#0B6640"
  patient-lilac: "#EDE8FD"
  patient-ink: "#2A1A5E"
typography:
  display-xl:
    fontFamily: "Montserrat (Latin), URW (Arabic)"
    fontSize: "54px"
    fontWeight: 700
  display-lg:
    fontFamily: "Montserrat (Latin), URW (Arabic)"
    fontSize: "40px"
    fontWeight: 700
  body-lg:
    fontFamily: "Montserrat (Latin), URW (Arabic)"
    fontSize: "17px"
    fontWeight: 400
spacing:
  xs: "8px"
  sm: "16px"
  md: "24px"
  lg: "48px"
  section: "96px"
components:
  button-primary:
    backgroundColor: "{colors.brand-navy}"
    textColor: "#FFFFFF"
    height: "44px"
  button-inverse:
    backgroundColor: "#FFFFFF"
    textColor: "{colors.brand-navy}"
    height: "44px"
---

## Overview

The page follows one patient, Mona, from booking to a paid invoice. Real MedDesk
screens are the imagery; there are no stock photos, drawn mock-ups or icon grids.
Sizes above are the desktop step; the full tables are in
`lib/src/landing/core/typography/app_text_styles.dart` and `core/spacing/`.

## Colors

Navy is the brand and carries the hero, the closing call and the footer. The five
stage colours are the appointment states of the clinic dashboard, in visit order
(`VisitStage` in `core/theme/landing_colors.dart`). `deep` fills a whole field
under white text; `hue` is only for small markers and the five-part strip. Do not
use a stage colour for anything that is not that state, or the role that owns it
(reception waits, doctors see, owners close). Lilac belongs to the
patient app section.

## Typography

Arabic uses URW with no letter spacing and looser lines, because the marks need
room. Latin uses Montserrat. Headings stand alone, with no small label above them.

## Layout

Content is capped at 1440px and starts at the reading edge. The visit stays pinned
while scrolling from 1024x600 upward; smaller windows and reduced motion get the
same five stages stacked. The full menu shows from 1180px.

## Elevation & Depth

Only product screens and phones cast a deep shadow. Text sections stay flat and are
separated by rules or by a change of field.

## Components

- `ScreenShot`, `ScreenSheet`, `PhoneFrame`: every product picture, in the page
  language. `ScreenShot.content` leaves out the dashboard's side menu.
- `PricingCard`: every plan lists the same limits and features in the same order.
  The navy one is computed, the paid plan that costs least per month; it is never
  picked by hand. The free trial is its own offer above the plans.
- `InlineVideo`: films in `web/videos/`, loaded only when pressed, one at a time.
- `StageStrip`: the five colours as a divider or as progress.
- `AppButton`: all actions, at least 44px high; `inverse*` variants go on navy.

## Do's and Don'ts

- Do use captures of the current product with invented patients and masked phones.
- Do say "coming soon" for anything a clinic cannot use yet.
- Don't add a control that does nothing. Links without a real address stay hidden.
- Don't add gradient text, emoji icons, or grids of identical icon cards.
