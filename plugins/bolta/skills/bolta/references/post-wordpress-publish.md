# Publishing a WordPress article now

Read for any request to publish a WordPress article, now or unattended, before [review](review.md). Saving, images and search details: [WordPress articles](post-wordpress.md).

## Know this

- Read `list-workspaces` for the target brand first. The yes is the user asking to publish this exact article, or a task they handed you that includes publishing it ([whose yes](review-authority.md)). A request for a draft is not a yes to publish.
- **New article**, `approval.this_connection_publishes_own_posts` true and a yes that covers publishing: `create-wordpress-blog-post` with `requested_action: "publish"`, the usual search details and images, and a stable `idempotency_key`. A draft already saved: publish that one; never create a second article.
- **Saved article** this person's AI app made, with that same permission: `get-post` for the exact post, then `publish-post` with `when: "now"` on its `post_id`. Draft and Pending Approval can both qualify under the server's own-post rule. Don't call `submit-for-review` or `approve-many-posts` first just because it is a draft or has a team review. A blocked self-approval flag is not a server refusal to publish.
- The server decides ownership, status, roles, client sign-off, active client review, quality and approval. Honor every host or Bolta check. Permission false or unknown, ownership unknown, or a refusal: follow [whose yes](review-authority.md). Never change settings, act as a reviewer, retry a refusal through another tool, or recreate the post to get it out.
- Unattended tasks use the same permission and also need a handed-over instruction to publish. Never approve for a person who isn't there.

## Done when

`get-post` and its WordPress details read back. Say live only once publishing is confirmed; give the real link and featured image when Bolta returns them, otherwise say what is unconfirmed.

## Always

- Follow the house rules in the Bolta skill.
- Say before the yes that going out is public on the site.
