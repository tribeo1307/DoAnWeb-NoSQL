(function () {
    'use strict';
    function initialize() {
    var $ = window.jQuery;
    if (!$) return;
    $(function () {
        var root = $('#productFeedback');
        if (!root.length) return;
        var admin = root.attr('data-admin') === 'true';
        var template = root.attr('data-url-template');
        var sequences = { Review: 0, Comment: 0 };
        function url(action) { return template.replace('ACTION', action); }
        function token() { return root.find('input[name="__RequestVerificationToken"]').first().val(); }
        function message(text, success) { root.find('.feedback-message').text(text || '').toggleClass('feedback-success', success === true); }
        function error(xhr) { message((xhr.responseJSON && xhr.responseJSON.message) || 'Chưa thực hiện được thao tác. Vui lòng thử lại.'); }
        function productId() { return admin ? $('#feedbackProductId').val() : root.attr('data-product-id'); }
        function updateStatistics(stats) {
            root.find('[data-feedback-stat]').each(function () { $(this).text(stats[$(this).attr('data-feedback-stat')]); });
            root.find('[data-feedback-star]').each(function () { $(this).text(stats.RatingCounts[$(this).attr('data-feedback-star')] || 0); });
            $('.feedback-review-count').text(stats.ReviewCount);
            $('.feedback-average').text(stats.AverageRating);
            $('.feedback-average-stars').each(function () {
                var group = $(this).empty(), size = group.attr('data-size');
                for (var star = 1; star <= 5; star++) {
                    var icon = star <= Math.floor(stats.AverageRating) ? 'fas fa-star text-yellow-400'
                        : (star === Math.ceil(stats.AverageRating) && stats.AverageRating % 1 !== 0 ? 'fas fa-star-half-alt text-yellow-400' : 'far fa-star text-gray-300');
                    $('<i>').addClass(icon + ' ' + size).appendTo(group);
                }
            });
            $('#feedbackTopRating').toggle(stats.ReviewCount > 0);
        }
        function renderItem(item) {
            var article = $('<article>').addClass('feedback-item').data('item', item);
            $('<strong>').text(item.AuthorName).appendTo(article);
            if (item.Rating !== null) $('<span>').addClass('feedback-rating').text(item.Rating + ' / 5 sao').appendTo(article);
            $('<small>').text(item.CreatedAt).appendTo(article);
            if (admin) {
                $('<span>').text(' Sản phẩm #' + item.ProductId + (item.IsVisible ? ' · Đang hiển thị' : ' · Đã ẩn')).appendTo(article);
            }
            $('<p>').addClass('feedback-content').text(item.Content).appendTo(article);
            if (item.CanManage) {
                $('<button type="button">').addClass('feedback-edit').text('Sửa').appendTo(article);
                $('<button type="button">').addClass('feedback-delete').text('Xóa').appendTo(article);
            }
            return article;
        }
        function load(section, page) {
            var kind = section.attr('data-kind');
            var sequence = ++sequences[kind];
            var data = section.find('.feedback-filter').serializeArray();
            data.push({ name: 'ProductId', value: productId() });
            data.push({ name: 'Page', value: page });
            data.push({ name: 'PageSize', value: 5 });
            section.find('.feedback-pagination button').prop('disabled', true);
            return $.getJSON(url(kind === 'Review' ? 'Reviews' : 'Comments'), $.param(data)).done(function (response) {
                if (sequence !== sequences[kind]) return;
                if (!response.success) { message(response.message); return; }
                var result = response.page;
                if (result.TotalPages > 0 && result.Page > result.TotalPages) { load(section, result.TotalPages); return; }
                var list = section.find('.feedback-list').empty();
                $.each(result.Items, function (_, item) { list.append(renderItem(item)); });
                if (!result.Items.length) $('<p>').text('Chưa có phản hồi phù hợp.').appendTo(list);
                section.attr('data-page', result.Page).attr('data-total-pages', result.TotalPages);
                section.find('.feedback-page-label').text('Trang ' + result.Page + ' / ' + Math.max(1, result.TotalPages) + ' (' + result.Total + ' kết quả)');
                section.find('.feedback-prev').prop('disabled', result.Page <= 1);
                section.find('.feedback-next').prop('disabled', result.Page >= result.TotalPages);
                updateStatistics(response.statistics);
            }).fail(function (xhr) { if (sequence === sequences[kind]) error(xhr); });
        }
        function refresh() { root.find('.feedback-section').each(function () { load($(this), parseInt($(this).attr('data-page'), 10) || 1); }); }
        function mutate(action, data, button) {
            data.__RequestVerificationToken = token();
            if (button) button.prop('disabled', true);
            return $.ajax({ url: url(action), type: 'POST', data: data }).done(function (response) {
                if (!response.success) { message(response.message); return; }
                message('Đã lưu thay đổi.', true); refresh();
            }).fail(error).always(function () { if (button) button.prop('disabled', false); });
        }
        root.find('.feedback-item').each(function () { $(this).data('item', JSON.parse($(this).attr('data-item'))).removeAttr('data-item'); });
        root.on('submit', '.feedback-filter', function (event) { event.preventDefault(); message(''); load($(this).closest('.feedback-section'), 1); });
        root.on('click', '.feedback-prev, .feedback-next', function () {
            var section = $(this).closest('.feedback-section');
            var page = parseInt(section.attr('data-page'), 10) + ($(this).hasClass('feedback-next') ? 1 : -1);
            load(section, page);
        });
        $('#feedbackProductId').on('change', function () { root.find('.feedback-section').attr('data-page', 1); refresh(); });
        root.on('submit', '#feedbackCommentForm', function (event) {
            event.preventDefault();
            var form = $(this);
            var data = { productId: productId() };
            $.each(form.serializeArray(), function (_, entry) { data[entry.name] = entry.value; });
            mutate('CreateComment', data, form.find('button[type=submit]')).done(function (response) {
                if (response.success) form.find('textarea').val('');
            });
        });
        root.on('click', '.feedback-delete', function () {
            var button = $(this), article = button.closest('.feedback-item');
            var kind = article.closest('.feedback-section').attr('data-kind');
            if (window.confirm('Xóa phản hồi này?')) mutate('Delete' + kind, { id: article.data('item').Id }, button);
        });
        root.on('click', '.feedback-edit', function () {
            var button = $(this), article = button.closest('.feedback-item'), item = article.data('item');
            var kind = article.closest('.feedback-section').attr('data-kind');
            var content = window.prompt('Nội dung phản hồi (tối đa 5000 ký tự):', item.Content);
            if (content === null) return;
            var data = { id: item.Id, content: content };
            if (kind === 'Review') {
                var rating = window.prompt('Số sao từ 1 đến 5:', item.Rating || 5);
                if (rating === null) return;
                if (!/^[1-5]$/.test(rating)) { message('Số sao phải từ 1 đến 5.'); return; }
                data.rating = rating;
            }
            if (admin) data.isVisible = window.confirm('Hiển thị phản hồi này? Chọn Hủy để ẩn.');
            mutate('Update' + kind, data, button);
        });
        $('#feedbackImport').on('click', function () {
            if (!window.confirm('Sao chép đánh giá cũ sang MongoDB? Dữ liệu SQL được giữ nguyên.')) return;
            mutate('ImportLegacyReviews', {}, $(this)).done(function (response) {
                if (response.success) message('Đã đối chiếu ' + response.imported + ' đánh giá từ SQL.', true);
            });
        });
    });
    }
    if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', initialize);
    else initialize();
})();
