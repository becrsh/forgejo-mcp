package forgejo

import (
	"context"
	"net/http"
	"net/url"
	"strconv"
	"time"

	forgejo_sdk "codeberg.org/mvdkleijn/forgejo-sdk/forgejo/v4"
)

// ListIssueComments lists the comments of an issue or pull request, with the
// response headers for X-Total-Count and Link. Raw HTTP because SDK v4 has no
// page and limit on this endpoint: Forgejo ignores them today, and a server
// that does page would otherwise cut a thread off at its default page size.
// A zero since or before is left out.
func ListIssueComments(ctx context.Context, owner, repo string, index int64, page, limit int, since, before time.Time) ([]*forgejo_sdk.Comment, http.Header, error) {
	query := url.Values{"page": {strconv.Itoa(max(page, 1))}, "limit": {strconv.Itoa(limit)}}
	if !since.IsZero() {
		query.Set("since", since.Format(time.RFC3339))
	}
	if !before.IsZero() {
		query.Set("before", before.Format(time.RFC3339))
	}
	var comments []*forgejo_sdk.Comment
	header, err := DoJSONWithHeader(ctx, http.MethodGet,
		APIPath("repos", owner, repo, "issues", index, "comments")+"?"+query.Encode(), nil, &comments)
	return comments, header, err
}
