# rein-ux-review

A [Rein](https://github.com/tupe12334/rein) program. It reviews one pull request or one ticket from the view of the person who uses the product, and returns UX findings. It never changes code and never posts.

## Install

```sh
rein install -g github:tupe12334/rein-ux-review#v0.4.0
```

## Use

From another program:

```rein
import { main as uxReview } from "ux-review";

const ux: Ux = await uxReview(target=pr);
```

The only input is `target`. It takes:

- a pull request link: the review reads the diff, the screenshots and the app code around the change, and finds problems a person meets. The information check covers the whole touched screen, also the parts the change did not touch.
- an issue link, a Jira ticket, or the path of a ticket draft file: the review finds the UX gaps that the ticket leaves open, before anyone builds it.

The answer is one `found` string: `-`, or one UX finding per line in the `Findings` grammar of review-handler's `findings.schema.json` (review-handler 0.26.0 and later), with `ux` as the check. The doc comment of `main` in `main.rein` states the line, and the caller checks it. Work that a user never meets returns `-`. A UX finding never blocks alone, so no line is critical. When a read fails, or a fact is false with no detail, the line is `Minor: ux: not checked: ...`, so a review that could not finish never reads as clean.

## Used by

- `review-handler` 0.20.0 and later: every pull request review adds the UX lines to its non-critical problems. A review-handler that types `found` as `Findings` refuses the old line format, so it needs ux-review 0.2.0 or later.
- `issue-creation` 0.8.0 and later: a feature request or a design gets the UX gaps added to its body before the issue opens.

## License

[PolyForm Shield 1.0.0](LICENSE).
