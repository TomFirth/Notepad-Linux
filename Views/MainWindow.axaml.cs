using Avalonia.Controls;
using Avalonia.Platform.Storage;
using System.IO;

namespace Notepad.Views;

public partial class MainWindow : Window
{
    private string? currentFile;

    public MainWindow()
    {
        InitializeComponent();
    }

    private void NewClick(object? sender, Avalonia.Interactivity.RoutedEventArgs e)
    {
        currentFile = null;
        Editor.Text = string.Empty;
    }

    private async void OpenClick(object? sender, Avalonia.Interactivity.RoutedEventArgs e)
    {
        var files = await StorageProvider.OpenFilePickerAsync(
            new FilePickerOpenOptions
            {
                AllowMultiple = false
            });

        if (files.Count == 0)
            return;

        currentFile = files[0].Path.LocalPath;

        Editor.Text = await File.ReadAllTextAsync(currentFile);
    }

    private async void SaveClick(object? sender, Avalonia.Interactivity.RoutedEventArgs e)
    {
        if (string.IsNullOrEmpty(currentFile))
        {
            SaveAsClick(sender, e);
            return;
        }

        await File.WriteAllTextAsync(
            currentFile,
            Editor.Text ?? string.Empty);
    }

    private async void SaveAsClick(object? sender, Avalonia.Interactivity.RoutedEventArgs e)
    {
        var file = await StorageProvider.SaveFilePickerAsync(
            new FilePickerSaveOptions
            {
                SuggestedFileName = "document.txt"
            });

        if (file == null)
            return;

        currentFile = file.Path.LocalPath;

        await File.WriteAllTextAsync(
            currentFile,
            Editor.Text ?? string.Empty);
    }
}