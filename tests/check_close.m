function check_close(actual, expected, rtol, what)
%CHECK_CLOSE  Error unless |actual - expected| <= rtol * |expected| element-wise.
err = abs(actual - expected) ./ max(abs(expected), realmin);
if any(~isfinite(actual(:))) || any(err(:) > rtol)
    [e, i] = max(err(:));
    error('check_close:fail', '%s: rel. error %.3g > %.3g (actual %.6g, expected %.6g)', ...
          what, e, rtol, actual(i), expected(i));
end
end
